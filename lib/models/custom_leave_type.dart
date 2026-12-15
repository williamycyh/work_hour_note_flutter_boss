/// 用户自建假别（SharedPreferences）。内置假别仍用 [Constants] 1–6，不进 prefs。
class CustomLeaveType {
  static const int idStart = 100;

  final int id;
  final String name;
  /// 1 = 有薪（不走按小时扣薪）
  final int isPaid;
  final int sortOrder;
  final int createdAt;
  final int updatedAt;
  final int isDeleted;

  const CustomLeaveType({
    required this.id,
    required this.name,
    this.isPaid = 0,
    this.sortOrder = 0,
    required this.createdAt,
    required this.updatedAt,
    this.isDeleted = 0,
  });

  bool get paid => isPaid == 1;
  bool get deleted => isDeleted == 1;

  CustomLeaveType copyWith({
    String? name,
    int? isPaid,
    int? sortOrder,
    int? updatedAt,
    int? isDeleted,
  }) {
    return CustomLeaveType(
      id: id,
      name: name ?? this.name,
      isPaid: isPaid ?? this.isPaid,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isDeleted: isDeleted ?? this.isDeleted,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'is_paid': isPaid,
        'sort_order': sortOrder,
        'created_at': createdAt,
        'updated_at': updatedAt,
        'is_deleted': isDeleted,
      };

  factory CustomLeaveType.fromMap(Map<String, dynamic> map) {
    return CustomLeaveType(
      id: (map['id'] as num?)?.toInt() ?? 0,
      name: map['name'] as String? ?? '',
      isPaid: (map['is_paid'] as num?)?.toInt() ?? 0,
      sortOrder: (map['sort_order'] as num?)?.toInt() ?? 0,
      createdAt: (map['created_at'] as num?)?.toInt() ?? 0,
      updatedAt: (map['updated_at'] as num?)?.toInt() ?? 0,
      isDeleted: (map['is_deleted'] as num?)?.toInt() ?? 0,
    );
  }
}
