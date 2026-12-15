import 'dart:math';

/// 老板版：员工绑定状态。
enum BossBindStatus {
  /// 老板手动添加，未邀请绑定
  none,

  /// 已生成邀请码，等待员工在个人版输入（需要后端，见 BossWorkspace 说明）
  invited,

  /// 员工已绑定（后端接通后由同步写入）
  bound,
}

/// 老板版：一名员工。
///
/// 每名员工拥有独立的本地数据库 `boss_employee_<id>.db` 和一份
/// 「员工专属设置」快照（薪资、加班倍率、班次、请假等），
/// 复用个人版的全记录模式计算逻辑。
class BossEmployee {
  BossEmployee({
    required this.id,
    required this.name,
    this.role = '',
    this.note = '',
    this.inviteCode = '',
    this.bindStatus = BossBindStatus.none,
    this.linkedUid,
    this.archived = false,
    int? createdAt,
    int? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now().millisecondsSinceEpoch,
        updatedAt = updatedAt ?? DateTime.now().millisecondsSinceEpoch;

  final String id;
  String name;

  /// 职位 / 备注，如「工讀生」「正職」
  String role;
  String note;
  String inviteCode;
  BossBindStatus bindStatus;

  /// 员工在个人版登录后的账号 uid（后端接通后写入）
  String? linkedUid;

  /// 离职：保留历史记录，但从在职列表隐藏
  bool archived;
  final int createdAt;
  int updatedAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'role': role,
        'note': note,
        'inviteCode': inviteCode,
        'bindStatus': bindStatus.name,
        'linkedUid': linkedUid,
        'archived': archived,
        'createdAt': createdAt,
        'updatedAt': updatedAt,
      };

  factory BossEmployee.fromJson(Map<String, dynamic> json) {
    return BossEmployee(
      id: json['id'] as String,
      name: (json['name'] ?? '') as String,
      role: (json['role'] ?? '') as String,
      note: (json['note'] ?? '') as String,
      inviteCode: (json['inviteCode'] ?? '') as String,
      bindStatus: BossBindStatus.values.firstWhere(
        (s) => s.name == json['bindStatus'],
        orElse: () => BossBindStatus.none,
      ),
      linkedUid: json['linkedUid'] as String?,
      archived: json['archived'] == true,
      createdAt: (json['createdAt'] as num?)?.toInt(),
      updatedAt: (json['updatedAt'] as num?)?.toInt(),
    );
  }

  /// 生成 6 位邀请码（去掉易混淆的 0/O/1/I）。
  static String generateInviteCode([Random? random]) {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final rnd = random ?? Random.secure();
    return List.generate(6, (_) => chars[rnd.nextInt(chars.length)]).join();
  }
}
