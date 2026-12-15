/// 日本地区薪资设定预设控除 / 手当（种子数据，非 UI 文案）。
class JpDefaultSalaryItems {
  JpDefaultSalaryItems._();

  /// 控除項目（法定社会保险・税金等）
  static const List<Map<String, dynamic>> defaultDeductionItems = [
    {'name': '健康保険料', 'amount': '0.0', 'selected': true},
    {'name': '厚生年金保険料', 'amount': '0.0', 'selected': true},
    {'name': '雇用保険料', 'amount': '0.0', 'selected': true},
    {'name': '所得税', 'amount': '0.0', 'selected': true},
    {'name': '住民税', 'amount': '0.0', 'selected': false},
    {'name': '介護保険料', 'amount': '0.0', 'selected': false},
    {'name': '組合費', 'amount': '0.0', 'selected': false},
    {'name': '社宅家賃', 'amount': '0.0', 'selected': false},
    {'name': '財形貯蓄', 'amount': '0.0', 'selected': false},
  ];

  /// 手当項目
  static const List<Map<String, dynamic>> defaultAllowanceItems = [
    {'name': '通勤手当', 'amount': '0.0', 'selected': true},
    {'name': '役職手当', 'amount': '0.0', 'selected': true},
    {'name': '皆勤手当', 'amount': '0.0', 'selected': true},
    {'name': '住宅手当', 'amount': '0.0', 'selected': false},
    {'name': '家族手当', 'amount': '0.0', 'selected': false},
    {'name': '資格手当', 'amount': '0.0', 'selected': false},
    {'name': '食事手当', 'amount': '0.0', 'selected': false},
    {'name': '夜勤手当', 'amount': '0.0', 'selected': false},
    {'name': '交代手当', 'amount': '0.0', 'selected': false},
  ];
}
