/// 韩国地区薪资设定预设扣除 / 津贴（种子数据）。
class KoDefaultSalaryItems {
  KoDefaultSalaryItems._();

  /// 공제항목（法定社会保险·税金等）
  static const List<Map<String, dynamic>> defaultDeductionItems = [
    {'name': '국민연금', 'amount': '0.0', 'selected': true},
    {'name': '건강보험', 'amount': '0.0', 'selected': true},
    {'name': '장기요양보험', 'amount': '0.0', 'selected': true},
    {'name': '고용보험', 'amount': '0.0', 'selected': true},
    {'name': '소득세', 'amount': '0.0', 'selected': true},
    {'name': '지방소득세', 'amount': '0.0', 'selected': true},
    {'name': '노조비', 'amount': '0.0', 'selected': false},
  ];

  /// 수당항목
  static const List<Map<String, dynamic>> defaultAllowanceItems = [
    {'name': '교통비', 'amount': '0.0', 'selected': true},
    {'name': '식대', 'amount': '0.0', 'selected': true},
    {'name': '직책수당', 'amount': '0.0', 'selected': false},
    {'name': '가족수당', 'amount': '0.0', 'selected': false},
    {'name': '야간근로수당', 'amount': '0.0', 'selected': false},
    {'name': '자격수당', 'amount': '0.0', 'selected': false},
    {'name': '상여금', 'amount': '0.0', 'selected': false},
  ];
}
