import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_note_app/models/salary_history.dart';
import 'package:flutter_note_app/models/work_record.dart';
import 'package:flutter_note_app/utils/salary_config.dart';
import 'package:flutter_note_app/utils/salary_history_helper.dart';
import 'package:flutter_note_app/utils/work_system_constants.dart';

void main() {
  SalaryHistory monthly({
    required String from,
    required double salary,
    String? company,
    int createdAt = 1,
  }) {
    return SalaryHistory(
      entryType: SalaryHistory.entryTypeMonthly,
      companyName: company,
      monthlySalary: salary,
      effectiveFrom: from,
      createdAt: createdAt,
      updatedAt: createdAt,
    );
  }

  SalaryHistory hourlyJob({
    required String from,
    required String jobId,
    required double wage,
    String? jobName,
    int createdAt = 1,
  }) {
    return SalaryHistory(
      entryType: SalaryHistory.entryTypeHourlyJob,
      hourlyWage: wage,
      jobId: jobId,
      jobName: jobName,
      effectiveFrom: from,
      createdAt: createdAt,
      updatedAt: createdAt,
    );
  }

  group('SalaryHistory.findApplicable', () {
    test('picks latest monthly entry on or before asOf', () {
      final entries = [
        monthly(from: '2026-01-01', salary: 250000),
        monthly(from: '2026-04-01', salary: 280000),
        monthly(from: '2026-07-01', salary: 300000),
      ];
      final hit = SalaryHistory.findApplicable(
        entries: entries,
        asOf: DateTime(2026, 5, 31),
        jobId: null,
      );
      expect(hit?.monthlySalary, 280000);
    });

    test('ignores hourly job rows when resolving monthly', () {
      final entries = [
        monthly(from: '2026-01-01', salary: 250000),
        hourlyJob(from: '2026-03-01', jobId: 'j1', wage: 1200),
      ];
      final hit = SalaryHistory.findApplicable(
        entries: entries,
        asOf: DateTime(2026, 3, 15),
        jobId: null,
      );
      expect(hit?.monthlySalary, 250000);
      expect(hit?.isMonthlyEntry, isTrue);
    });

    test('ignores name-only hourly rows even without job_id (legacy)', () {
      final legacyHourly = SalaryHistory(
        // 模拟旧数据：无 entry_type、无 job_id、只有店名
        hourlyWage: 1200,
        jobName: 'Cafe',
        effectiveFrom: '2026-03-01',
        createdAt: 2,
        updatedAt: 2,
      );
      expect(legacyHourly.isHourlyJobEntry, isTrue);

      final entries = [
        monthly(from: '2026-01-01', salary: 250000),
        legacyHourly,
      ];
      final hit = SalaryHistory.findApplicable(
        entries: entries,
        asOf: DateTime(2026, 3, 15),
        jobId: null,
      );
      expect(hit?.monthlySalary, 250000);
    });

    test('resolveEntryType backfills from job fields', () {
      expect(
        SalaryHistory.resolveEntryType(raw: null, jobId: 'j1', jobName: 'A'),
        SalaryHistory.entryTypeHourlyJob,
      );
      expect(
        SalaryHistory.resolveEntryType(raw: '', jobId: null, jobName: null),
        SalaryHistory.entryTypeMonthly,
      );
      expect(
        SalaryHistory.resolveEntryType(
          raw: SalaryHistory.entryTypeMonthly,
          jobId: null,
          jobName: null,
        ),
        SalaryHistory.entryTypeMonthly,
      );
    });

    test('resolves hourly job by jobId', () {
      final entries = [
        hourlyJob(
            from: '2026-01-01', jobId: 'cafe', wage: 1100, jobName: 'Cafe'),
        hourlyJob(
            from: '2026-02-01', jobId: 'cafe', wage: 1200, jobName: 'Cafe'),
        hourlyJob(
            from: '2026-02-01', jobId: 'shop', wage: 1500, jobName: 'Shop'),
      ];
      final hit = SalaryHistory.findApplicable(
        entries: entries,
        asOf: DateTime(2026, 2, 20),
        jobId: 'cafe',
      );
      expect(hit?.hourlyWage, 1200);
      expect(hit?.jobId, 'cafe');
    });

    test('same effective_from prefers later createdAt', () {
      final entries = [
        monthly(from: '2026-04-01', salary: 250000, createdAt: 100),
        monthly(from: '2026-04-01', salary: 260000, createdAt: 200),
      ];
      final hit = SalaryHistory.findApplicable(
        entries: entries,
        asOf: DateTime(2026, 4, 15),
        jobId: null,
      );
      expect(hit?.monthlySalary, 260000);
    });
    test('same salary later date still covers earlier months via prior row',
        () {
      final entries = [
        monthly(from: '2026-01-01', salary: 300000, createdAt: 1),
        monthly(from: '2026-06-01', salary: 300000, createdAt: 2),
      ];
      expect(
        SalaryHistory.findApplicable(
          entries: entries,
          asOf: DateTime(2026, 3, 31),
          jobId: null,
        )?.effectiveFrom,
        '2026-01-01',
      );
      expect(
        SalaryHistory.findApplicable(
          entries: entries,
          asOf: DateTime(2026, 6, 30),
          jobId: null,
        )?.effectiveFrom,
        '2026-06-01',
      );
    });
  });

  group('sortForHistoryPage', () {
    test('pins current monthly, then active, then voided', () {
      final current = monthly(
        from: '2026-09-01',
        salary: 300000,
        company: 'NewCo',
        createdAt: 3,
      );
      final olderActive = monthly(
        from: '2026-01-01',
        salary: 250000,
        company: 'OldCo',
        createdAt: 1,
      );
      final voided = SalaryHistory(
        entryType: SalaryHistory.entryTypeMonthly,
        companyName: 'Temp',
        monthlySalary: 280000,
        effectiveFrom: '2026-10-01',
        createdAt: 2,
        updatedAt: 2,
        isDeleted: 1,
      );
      final sorted = SalaryHistoryHelper.sortForHistoryPage(
        items: [voided, olderActive, current],
        currentCompanyName: 'NewCo',
        currentEffectiveFrom: DateTime(2026, 9, 1),
        currentMonthlySalary: 300000,
      );
      expect(sorted.map((e) => e.effectiveFrom).toList(), [
        '2026-09-01',
        '2026-01-01',
        '2026-10-01',
      ]);
    });
  });

  group('sameMonthlySalaryCore', () {
    test('company or hourly change alone is still same core', () {
      final latest = SalaryHistory(
        entryType: SalaryHistory.entryTypeMonthly,
        companyName: 'OldCo',
        monthlySalary: 50000,
        hourlyWage: 200,
        jobId: 'job-1',
        effectiveFrom: '2026-01-01',
      );
      expect(
        SalaryHistoryHelper.sameMonthlySalaryCore(
          latest,
          monthlySalary: 50000,
          jobId: 'job-1',
        ),
        isTrue,
      );
    });

    test('monthly salary change is not same core', () {
      final latest = SalaryHistory(
        entryType: SalaryHistory.entryTypeMonthly,
        companyName: 'Co',
        monthlySalary: 50000,
        jobId: 'job-1',
        effectiveFrom: '2026-01-01',
      );
      expect(
        SalaryHistoryHelper.sameMonthlySalaryCore(
          latest,
          monthlySalary: 55000,
          jobId: 'job-1',
        ),
        isFalse,
      );
    });
  });

  group('monthly job start', () {
    SalaryHistory row(String from, String? jobId, {String? company}) {
      return SalaryHistory(
        entryType: SalaryHistory.entryTypeMonthly,
        companyName: company,
        monthlySalary: 300000,
        jobId: jobId,
        effectiveFrom: from,
      );
    }

    test('single job has no start', () {
      final entries = [row('2026-10-15', 'job-a')];
      expect(
        SalaryHistoryHelper.monthlyJobStart(
          entries: entries,
          monthlyJobId: 'job-a',
        ),
        isNull,
      );
    });

    test('after change job, start is earliest row of current id', () {
      final entries = [
        row('2025-04-01', 'job-a'),
        row('2026-11-01', 'job-b'),
        row('2027-04-01', 'job-b'),
      ];
      expect(
        SalaryHistoryHelper.monthlyJobStart(
          entries: entries,
          monthlyJobId: 'job-b',
        ),
        DateTime(2026, 11, 1),
      );
    });

    test('salary lookup before job start ignores current id', () {
      final entries = [
        row('2025-04-01', 'job-a'),
        row('2026-11-01', 'job-b'),
      ];
      expect(
        SalaryHistoryHelper.monthlyJobIdAsOf(
          entries: entries,
          monthlyJobId: 'job-b',
          asOf: DateTime(2026, 10, 31),
        ),
        isNull,
      );
      expect(
        SalaryHistoryHelper.monthlyJobIdAsOf(
          entries: entries,
          monthlyJobId: 'job-b',
          asOf: DateTime(2026, 11, 30),
        ),
        'job-b',
      );
    });

    test('legacy backfill puts all old rows in current job (ignores company)',
        () {
      final old = row('2025-04-01', null, company: 'OldCo');
      final cur = row('2026-10-15', null, company: 'NewCo');
      final tagged = row('2026-10-20', 'job-x');
      final ids = SalaryHistoryHelper.legacyMonthlyJobIds(
        entries: [cur, old, tagged],
        currentJobId: 'job-cur',
      );
      expect(ids, {old.id: 'job-cur', cur.id: 'job-cur'});
      expect(
        SalaryHistoryHelper.monthlyJobStart(
          entries: [
            row('2025-04-01', 'job-cur', company: 'OldCo'),
            row('2026-10-15', 'job-cur', company: 'NewCo'),
          ],
          monthlyJobId: 'job-cur',
        ),
        isNull,
      );
    });

    test('findApplicableMonthly ignores other job ids', () {
      final entries = [
        SalaryHistory(
          entryType: SalaryHistory.entryTypeMonthly,
          companyName: 'Old',
          monthlySalary: 200000,
          jobId: 'job-old',
          effectiveFrom: '2026-01-01',
        ),
        SalaryHistory(
          entryType: SalaryHistory.entryTypeMonthly,
          companyName: 'New',
          monthlySalary: 300000,
          jobId: 'job-new',
          effectiveFrom: '2026-10-01',
        ),
      ];
      final hit = SalaryHistoryHelper.findApplicableMonthly(
        entries: entries,
        asOf: DateTime(2026, 10, 15),
        monthlyJobId: 'job-new',
      );
      expect(hit?.monthlySalary, 300000);
      expect(hit?.jobId, 'job-new');
    });
  });

  group('MidCycleMonthlySalaryTip', () {
    test('fromHistory returns tip when salary changes mid-cycle', () {
      final entries = [
        monthly(from: '2026-01-01', salary: 250000),
        monthly(from: '2026-04-15', salary: 280000),
      ];
      final tip = MidCycleMonthlySalaryTip.fromHistory(
        entries: entries,
        cycleStart: DateTime(2026, 4, 1),
        cycleEnd: DateTime(2026, 4, 30),
      );
      expect(tip, isNotNull);
      expect(tip!.effectiveFrom, DateTime(2026, 4, 15));
      expect(tip.newSalary, 280000);
      expect(tip.previousSalary, 250000);
    });

    test('fromHistory is null when no change inside cycle', () {
      final entries = [
        monthly(from: '2026-01-01', salary: 250000),
        monthly(from: '2026-05-01', salary: 280000),
      ];
      final tip = MidCycleMonthlySalaryTip.fromHistory(
        entries: entries,
        cycleStart: DateTime(2026, 4, 1),
        cycleEnd: DateTime(2026, 4, 30),
      );
      expect(tip, isNull);
    });
  });

  group('resolveMonthlySalaryForRecords fallback', () {
    test('still uses record snapshots when no history wired', () {
      final records = [
        WorkRecord(
          date: DateTime(2026, 1, 5),
          duration: 480,
          systemType: WorkSystemConstants.monthlySalaryOvertimeOnly,
          monthlySalary: 250000,
        ),
      ];
      expect(
        SalaryConfig.resolveMonthlySalaryForRecords(
          records,
          {SalaryConfig.monthlySalary: '320000'},
        ),
        250000,
      );
    });
  });
}
