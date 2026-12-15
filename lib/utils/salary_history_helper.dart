import 'dart:async';

import 'package:shared_preferences/shared_preferences.dart';

import '../db/database_helper.dart';
import '../db/firebase_helper.dart';
import '../db/pref_helper.dart';
import '../models/salary_history.dart';
import '../models/work_record.dart';
import 'salary_config.dart';

/// 薪资履历写入 / 查询 / 首次从 prefs 灌入。
class SalaryHistoryHelper {
  static const String _seededKey = 'salary_history_seeded_v1';
  static Future<void>? _seedFuture;

  /// 确保已从当前设置灌过首条履历（只跑一次）。
  static Future<void> ensureSeeded() {
    return _seedFuture ??= _ensureSeededImpl();
  }

  static Future<void> _ensureSeededImpl() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_seededKey) == true) return;

    try {
      final existing = await DatabaseHelper.instance.getSalaryHistoryCount();
      if (existing > 0) {
        await prefs.setBool(_seededKey, true);
        return;
      }

      // 不再用「今天 + 当前设置」自动灌月薪履历：
      // 否则设置页先写 prefs 再记履历时，会先插一条「今天+新月薪」，
      // 用户选的更早生效日因内容相同被跳过，看起来像「8月的薪但日期是今天」。
      // 月薪履历只在用户保存设置时按所选生效日写入。
      // 时薪工作仍灌一条，便于履历页能看到已有兼职。
      // 无 job_id 的旧数据跳过，避免混进月薪履历。
      final config = await SalaryConfig.load();
      final company = SalaryConfig.getCompanyName(config);
      final jobs = await PrefHelper().getHourlyWageJobs();
      final jobSeedDay = DateTime.now();
      for (final job in jobs) {
        final jobId = job['id']?.toString().trim() ?? '';
        final jobName = job['name']?.toString().trim() ?? '';
        final wage = _jobWage(job);
        if (jobId.isEmpty || wage == null || wage <= 0) continue;
        await DatabaseHelper.instance.insertSalaryHistory(
          SalaryHistory(
            entryType: SalaryHistory.entryTypeHourlyJob,
            companyName: company.isEmpty ? null : company,
            hourlyWage: wage,
            jobId: jobId,
            jobName: jobName.isEmpty ? null : jobName,
            effectiveFrom: SalaryHistory.formatEffectiveDate(jobSeedDay),
          ),
          triggerSync: false,
        );
      }

      await prefs.setBool(_seededKey, true);
      if (jobs.any((j) => (j['id']?.toString().trim() ?? '').isNotEmpty)) {
        unawaited(FirebaseHelper.instance.syncUnsyncedRecordsBackgroundAuto());
      }
    } catch (e) {
      _seedFuture = null;
      rethrow;
    }
  }

  /// 设置页改公司 / 月薪 / 全局时薪后调用。
  ///
  /// [asNewJob] 为 true：换工作发新 id；否则普通保存发／复用 id 并回填无 id 旧数据。
  static Future<void> recordCurrentSalarySettings({
    DateTime? effectiveFrom,
    bool asNewJob = false,
  }) async {
    final day = effectiveFrom ?? DateTime.now();
    await SalaryConfig.saveEffectiveFrom(day);
    await ensureSeeded();
    final jobId = asNewJob
        ? await SalaryConfig.beginNewMonthlyJob()
        : await SalaryConfig.ensureMonthlyJobIdOnSave();
    final config = await SalaryConfig.load();
    final company = SalaryConfig.getCompanyName(config);
    final monthly = SalaryConfig.getMonthlySalary(config);
    final hourly = SalaryConfig.getHourlySalary(config);

    await appendIfChanged(
      entryType: SalaryHistory.entryTypeMonthly,
      companyName: company.isEmpty ? null : company,
      monthlySalary: monthly > 0 ? monthly : null,
      hourlyWage: hourly > 0 ? hourly : null,
      jobId: jobId,
      jobName: null,
      effectiveFrom: day,
    );
    // 仅作废「同一工作」上比本次更晚的履历；换工作用新 id，不会动到旧工作
    await softDeleteMonthlyHistoryAfter(day, jobId: jobId);
  }

  /// 是否存在比 [effectiveFrom] 更晚的未删除月薪履历（用于保存前提示）。
  static Future<bool> hasMonthlyHistoryAfter(DateTime effectiveFrom) async {
    await ensureSeeded();
    final jobId = await SalaryConfig.loadMonthlyJobId();
    final n = await DatabaseHelper.instance.countMonthlySalaryHistoryAfter(
      SalaryHistory.formatEffectiveDate(effectiveFrom),
      jobId: jobId.isEmpty ? null : jobId,
    );
    return n > 0;
  }

  /// 软删除生效日晚于 [effectiveFrom] 的月薪履历（同一 [jobId]）。
  static Future<int> softDeleteMonthlyHistoryAfter(
    DateTime effectiveFrom, {
    String? jobId,
  }) async {
    return DatabaseHelper.instance.softDeleteMonthlySalaryHistoryAfter(
      SalaryHistory.formatEffectiveDate(effectiveFrom),
      jobId: jobId,
    );
  }

  /// 时薪工作新增 / 编辑后调用。
  static Future<void> recordHourlyJob({
    required Map<String, dynamic> job,
    DateTime? effectiveFrom,
  }) async {
    await ensureSeeded();
    final jobId = job['id']?.toString().trim() ?? '';
    final jobName = job['name']?.toString().trim() ?? '';
    final wage = _jobWage(job);
    // 必须有 job_id，否则无法与月薪履历区分 / 按店查询
    if (jobId.isEmpty || wage == null || wage <= 0) {
      return;
    }

    final config = await SalaryConfig.load();
    final company = SalaryConfig.getCompanyName(config);

    await appendIfChanged(
      entryType: SalaryHistory.entryTypeHourlyJob,
      companyName: company.isEmpty ? null : company,
      monthlySalary: null,
      hourlyWage: wage,
      jobId: jobId,
      jobName: jobName.isEmpty ? null : jobName,
      effectiveFrom: effectiveFrom ?? DateTime.now(),
    );
  }

  /// 写入履历（有变才插）。
  ///
  /// **月薪档**：只有月薪变了、或生效日比最近一条更晚 → 新开一条。
  /// 仅改公司名／时薪 → 原地更新最近一条展示字段，不多条。
  /// 内容（月薪）相同且生效日往前 → 修正最近一条日期（可顺带同步公司名／时薪）。
  ///
  /// **时薪店档**：仍按店名／时薪等完整内容比对（原逻辑）。
  static Future<bool> appendIfChanged({
    required String entryType,
    String? companyName,
    double? monthlySalary,
    double? hourlyWage,
    String? jobId,
    String? jobName,
    required DateTime effectiveFrom,
  }) async {
    await ensureSeeded();

    final latest = await DatabaseHelper.instance.getLatestSalaryHistory(
      jobId: jobId,
      entryType: entryType,
    );
    final dateKey = SalaryHistory.formatEffectiveDate(effectiveFrom);
    final isMonthly = entryType == SalaryHistory.entryTypeMonthly;

    if (latest != null && latest.entryType == entryType) {
      final sameCore = isMonthly
          ? sameMonthlySalaryCore(
              latest,
              monthlySalary: monthlySalary,
              jobId: jobId,
            )
          : _sameContent(
              latest,
              companyName: companyName,
              monthlySalary: monthlySalary,
              hourlyWage: hourlyWage,
              jobId: jobId,
              jobName: jobName,
            );

      if (sameCore) {
        if (latest.effectiveFrom == dateKey) {
          if (isMonthly &&
              _monthlyDisplayChanged(
                latest,
                companyName: companyName,
                hourlyWage: hourlyWage,
              )) {
            await DatabaseHelper.instance.updateSalaryHistoryMonthlyDisplay(
              id: latest.id,
              companyName: _emptyToNull(companyName),
              hourlyWage: _positiveOrNull(hourlyWage),
            );
            return true;
          }
          return false;
        }
        // 只把生效日往前改：原地修正，避免留下「新月薪 + 偏晚旧日期」
        if (dateKey.compareTo(latest.effectiveFrom) < 0) {
          if (isMonthly) {
            await DatabaseHelper.instance.updateSalaryHistoryMonthlyDisplay(
              id: latest.id,
              companyName: _emptyToNull(companyName),
              hourlyWage: _positiveOrNull(hourlyWage),
              effectiveFrom: dateKey,
            );
          } else {
            await DatabaseHelper.instance.updateSalaryHistoryEffectiveFrom(
              latest.id,
              dateKey,
            );
          }
          return true;
        }
        // 往后挪：插新行，旧行继续覆盖中间月份
      }
    }

    await DatabaseHelper.instance.insertSalaryHistory(
      SalaryHistory(
        entryType: entryType,
        companyName: _emptyToNull(companyName),
        monthlySalary: _positiveOrNull(monthlySalary),
        hourlyWage: _positiveOrNull(hourlyWage),
        jobId: _emptyToNull(jobId),
        jobName: _emptyToNull(jobName),
        effectiveFrom: dateKey,
      ),
    );
    return true;
  }

  /// 月薪履历是否算「同一档核心」：只看月薪 + job id（公司名／时薪不算新开条件）。
  static bool sameMonthlySalaryCore(
    SalaryHistory latest, {
    double? monthlySalary,
    String? jobId,
  }) {
    return _amountKey(latest.monthlySalary) ==
            _amountKey(_positiveOrNull(monthlySalary)) &&
        _norm(latest.jobId) == _norm(jobId);
  }

  static bool _monthlyDisplayChanged(
    SalaryHistory latest, {
    String? companyName,
    double? hourlyWage,
  }) {
    return _norm(latest.companyName) != _norm(companyName) ||
        _amountKey(latest.hourlyWage) !=
            _amountKey(_positiveOrNull(hourlyWage));
  }

  /// 结算周期末日应使用的基本月薪；无履历返回 null。
  static Future<double?> monthlySalaryAsOf(DateTime asOf) async {
    await ensureSeeded();
    final jobId = await SalaryConfig.loadMonthlyJobId();
    final entries = await DatabaseHelper.instance.getSalaryHistoryEntries(
      monthlyOnly: true,
    );
    final hit = findApplicableMonthly(
      entries: entries,
      asOf: asOf,
      monthlyJobId: monthlyJobIdAsOf(
        entries: entries,
        monthlyJobId: jobId,
        asOf: asOf,
      ),
    );
    final v = hit?.monthlySalary;
    if (v == null || v <= 0) return null;
    return v;
  }

  /// 月薪履历：取 asOf 当日生效档。
  ///
  /// [monthlyJobId] 非空：有 id 的履历必须匹配；无 id 旧履历仍可参与（兼容未回填）。
  static SalaryHistory? findApplicableMonthly({
    required List<SalaryHistory> entries,
    required DateTime asOf,
    String? monthlyJobId,
  }) {
    final asOfKey = SalaryHistory.formatEffectiveDate(asOf);
    final want = (monthlyJobId ?? '').trim();

    SalaryHistory? best;
    for (final e in entries) {
      if (e.isDeleted == 1 || !e.isMonthlyEntry) continue;
      if (e.effectiveFrom.isEmpty || e.effectiveFrom.compareTo(asOfKey) > 0) {
        continue;
      }
      final eJob = _norm(e.jobId);
      if (want.isNotEmpty && eJob.isNotEmpty && eJob != want) continue;
      if (best == null) {
        best = e;
        continue;
      }
      final cmp = e.effectiveFrom.compareTo(best.effectiveFrom);
      if (cmp > 0 || (cmp == 0 && e.createdAt >= best.createdAt)) {
        best = e;
      }
    }
    return best;
  }

  /// 与薪资设定页同一数据源的「当前月薪工作」（jobId 可能为空）。
  static Future<({String companyName, DateTime effectiveFrom, String jobId})>
      loadCurrentMonthlyJobFromSettings() async {
    final config = await SalaryConfig.load();
    return (
      companyName: SalaryConfig.getCompanyName(config),
      effectiveFrom: SalaryConfig.getEffectiveFrom(config),
      jobId: await SalaryConfig.loadMonthlyJobId(),
    );
  }

  /// 当前工作开始日：该 id 履历里最早的生效日。
  ///
  /// 履历里没有别的工作（只有这一份）时返回 null。
  static DateTime? monthlyJobStart({
    required List<SalaryHistory> entries,
    required String monthlyJobId,
  }) {
    final want = monthlyJobId.trim();
    if (want.isEmpty) return null;
    String? startKey;
    var hasOtherJob = false;
    for (final e in entries) {
      if (e.isDeleted == 1 || !e.isMonthlyEntry || e.effectiveFrom.isEmpty) {
        continue;
      }
      final eJob = _norm(e.jobId);
      if (eJob == want) {
        if (startKey == null || e.effectiveFrom.compareTo(startKey) < 0) {
          startKey = e.effectiveFrom;
        }
      } else if (eJob.isNotEmpty) {
        hasOtherJob = true;
      }
    }
    if (startKey == null || !hasOtherJob) return null;
    return SalaryHistory.parseEffectiveDate(startKey);
  }

  /// 查 [asOf] 当天月薪时用哪个工作 id：早于当前工作开始日则不限 id（按日期取当时那份工作）。
  static String? monthlyJobIdAsOf({
    required List<SalaryHistory> entries,
    required String monthlyJobId,
    required DateTime asOf,
  }) {
    final want = monthlyJobId.trim();
    if (want.isEmpty) return null;
    final start = monthlyJobStart(entries: entries, monthlyJobId: want);
    final day = DateTime(asOf.year, asOf.month, asOf.day);
    if (start != null && day.isBefore(start)) return null;
    return want;
  }

  /// 老月薪履历（无 id）全部归到 [currentJobId]（升级前没有「换工作」，视为同一份工作）。
  static Map<String, String> legacyMonthlyJobIds({
    required List<SalaryHistory> entries,
    required String currentJobId,
  }) {
    return {
      for (final e in entries)
        if (e.isDeleted == 0 && e.isMonthlyEntry && _norm(e.jobId).isEmpty)
          e.id: currentJobId,
    };
  }

  /// 周期内若月薪有变更，返回「从哪天起用新月薪」提示信息；否则 null。
  static Future<MidCycleMonthlySalaryTip?> midCycleMonthlySalaryTip({
    required DateTime cycleStart,
    required DateTime cycleEnd,
    Iterable<WorkRecord>? periodRecords,
  }) async {
    await ensureSeeded();
    final jobId = await SalaryConfig.loadMonthlyJobId();
    final entries = await DatabaseHelper.instance.getSalaryHistoryEntries(
      monthlyOnly: true,
    );
    final fromHistory = MidCycleMonthlySalaryTip.fromHistory(
      entries: entries,
      cycleStart: cycleStart,
      cycleEnd: cycleEnd,
      monthlyJobId: monthlyJobIdAsOf(
        entries: entries,
        monthlyJobId: jobId,
        asOf: cycleEnd,
      ),
    );
    if (fromHistory != null) return fromHistory;
    if (periodRecords == null) return null;
    return MidCycleMonthlySalaryTip.fromRecordSnapshots(
      records: periodRecords,
      cycleStart: cycleStart,
      cycleEnd: cycleEnd,
    );
  }

  static Future<List<SalaryHistory>> listAll({bool includeDeleted = false}) {
    return DatabaseHelper.instance.getSalaryHistoryEntries(
      includeDeleted: includeDeleted,
    );
  }

  /// 履历页：含已作废；当前生效月薪档置顶（与设定页 prefs 对齐）。
  static Future<List<SalaryHistory>> listForHistoryPage() async {
    await ensureSeeded();
    final currentJob = await loadCurrentMonthlyJobFromSettings();
    final config = await SalaryConfig.load();
    final currentMonthly = SalaryConfig.getMonthlySalary(config);
    final items = await listAll(includeDeleted: true);
    return sortForHistoryPage(
      items: items,
      currentCompanyName: currentJob.companyName,
      currentEffectiveFrom: currentJob.effectiveFrom,
      currentMonthlySalary: currentMonthly,
      currentJobId: currentJob.jobId,
    );
  }

  /// 是否为设定页「当前生效」对应的月薪履历（未作废）。
  static bool isCurrentMonthlyJobEntry({
    required SalaryHistory item,
    required String currentCompanyName,
    required DateTime currentEffectiveFrom,
    required double currentMonthlySalary,
    String? currentJobId,
  }) {
    if (item.isDeleted == 1 || !item.isMonthlyEntry) return false;
    final wantJob = _norm(currentJobId);
    final itemJob = _norm(item.jobId);
    if (wantJob.isNotEmpty && itemJob.isNotEmpty && itemJob != wantJob) {
      return false;
    }
    final fromKey = SalaryHistory.formatEffectiveDate(currentEffectiveFrom);
    if (item.effectiveFrom != fromKey) return false;
    if (_norm(item.companyName) != _norm(currentCompanyName)) return false;
    final m = item.monthlySalary;
    if (m == null || m <= 0) {
      return currentMonthlySalary <= 0;
    }
    return (m - currentMonthlySalary).abs() < 0.005;
  }

  static List<SalaryHistory> sortForHistoryPage({
    required List<SalaryHistory> items,
    required String currentCompanyName,
    required DateTime currentEffectiveFrom,
    required double currentMonthlySalary,
    String? currentJobId,
  }) {
    int rank(SalaryHistory e) {
      if (isCurrentMonthlyJobEntry(
        item: e,
        currentCompanyName: currentCompanyName,
        currentEffectiveFrom: currentEffectiveFrom,
        currentMonthlySalary: currentMonthlySalary,
        currentJobId: currentJobId,
      )) {
        return 0;
      }
      if (e.isDeleted == 1) return 2;
      return 1;
    }

    final sorted = List<SalaryHistory>.from(items);
    sorted.sort((a, b) {
      final ra = rank(a);
      final rb = rank(b);
      if (ra != rb) return ra.compareTo(rb);
      final c = b.effectiveFrom.compareTo(a.effectiveFrom);
      if (c != 0) return c;
      return b.createdAt.compareTo(a.createdAt);
    });
    return sorted;
  }

  static Future<void> delete(String id) async {
    await DatabaseHelper.instance.softDeleteSalaryHistory(id);
  }

  static bool _sameContent(
    SalaryHistory latest, {
    String? companyName,
    double? monthlySalary,
    double? hourlyWage,
    String? jobId,
    String? jobName,
  }) {
    return _norm(latest.companyName) == _norm(companyName) &&
        _amountKey(latest.monthlySalary) ==
            _amountKey(_positiveOrNull(monthlySalary)) &&
        _amountKey(latest.hourlyWage) ==
            _amountKey(_positiveOrNull(hourlyWage)) &&
        _norm(latest.jobId) == _norm(jobId) &&
        _norm(latest.jobName) == _norm(jobName);
  }

  static String _norm(String? v) => (v ?? '').trim();

  static String _amountKey(double? v) {
    if (v == null || v <= 0) return '';
    return v.toStringAsFixed(2);
  }

  static String? _emptyToNull(String? v) {
    final t = v?.trim() ?? '';
    return t.isEmpty ? null : t;
  }

  static double? _positiveOrNull(double? v) {
    if (v == null || v <= 0) return null;
    return v;
  }

  static double? _jobWage(Map<String, dynamic> job) {
    final raw = job['agreedHourlyWage'] ?? job['wage'];
    if (raw is num) return raw.toDouble();
    return double.tryParse(raw?.toString() ?? '');
  }
}

/// 周期内月薪变更提示（只提示，不折算）。
class MidCycleMonthlySalaryTip {
  final DateTime effectiveFrom;
  final double newSalary;
  final double? previousSalary;

  const MidCycleMonthlySalaryTip({
    required this.effectiveFrom,
    required this.newSalary,
    this.previousSalary,
  });

  /// 履历：周期内生效、且与前一天所用月薪不同的最后一次变更。
  static MidCycleMonthlySalaryTip? fromHistory({
    required List<SalaryHistory> entries,
    required DateTime cycleStart,
    required DateTime cycleEnd,
    String? monthlyJobId,
  }) {
    final start = DateTime(cycleStart.year, cycleStart.month, cycleStart.day);
    final end = DateTime(cycleEnd.year, cycleEnd.month, cycleEnd.day);
    final startKey = SalaryHistory.formatEffectiveDate(start);
    final endKey = SalaryHistory.formatEffectiveDate(end);
    final wantJob = (monthlyJobId ?? '').trim();

    final sorted = entries.where((e) => e.isDeleted != 1).toList()
      ..sort((a, b) {
        final c = a.effectiveFrom.compareTo(b.effectiveFrom);
        if (c != 0) return c;
        return a.createdAt.compareTo(b.createdAt);
      });

    MidCycleMonthlySalaryTip? tip;
    for (final e in sorted) {
      if (!e.isMonthlyEntry) continue;
      final eJob = (e.jobId ?? '').trim();
      if (wantJob.isNotEmpty && eJob.isNotEmpty && eJob != wantJob) continue;
      final salary = e.monthlySalary;
      if (salary == null || salary <= 0) continue;
      if (e.effectiveFrom.compareTo(startKey) < 0) continue;
      if (e.effectiveFrom.compareTo(endKey) > 0) continue;

      final day = SalaryHistory.parseEffectiveDate(e.effectiveFrom);
      if (day == null) continue;
      final prev = SalaryHistoryHelper.findApplicableMonthly(
        entries: entries,
        asOf: day.subtract(const Duration(days: 1)),
        monthlyJobId: monthlyJobId,
      );
      final prevSalary = prev?.monthlySalary;
      if (prevSalary == null || prevSalary <= 0) continue;
      if ((prevSalary - salary).abs() < 0.005) continue;

      tip = MidCycleMonthlySalaryTip(
        effectiveFrom: day,
        newSalary: salary,
        previousSalary: prevSalary,
      );
    }
    return tip;
  }

  /// 打卡快照兜底：周期内出现两种月薪时，提示较晚那档的首日。
  static MidCycleMonthlySalaryTip? fromRecordSnapshots({
    required Iterable<WorkRecord> records,
    required DateTime cycleStart,
    required DateTime cycleEnd,
  }) {
    final start = DateTime(cycleStart.year, cycleStart.month, cycleStart.day);
    final end = DateTime(cycleEnd.year, cycleEnd.month, cycleEnd.day);

    final points = <({DateTime day, double salary})>[];
    for (final r in records) {
      final v = r.monthlySalary;
      if (v == null || v <= 0) continue;
      final day = DateTime(r.date.year, r.date.month, r.date.day);
      if (day.isBefore(start) || day.isAfter(end)) continue;
      points.add((day: day, salary: v));
    }
    if (points.isEmpty) return null;
    points.sort((a, b) => a.day.compareTo(b.day));

    final first = points.first.salary;
    for (final p in points) {
      if ((p.salary - first).abs() >= 0.005) {
        return MidCycleMonthlySalaryTip(
          effectiveFrom: p.day,
          newSalary: p.salary,
          previousSalary: first,
        );
      }
    }
    return null;
  }
}
