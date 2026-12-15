/// 新加坡地区薪资设定预设扣项 / 津贴（种子数据）。
class SgDefaultSalaryItems {
  SgDefaultSalaryItems._();

  static const List<Map<String, dynamic>> defaultDeductionItems = [
    {'name': 'CPF (employee)', 'amount': '0.0', 'selected': true},
    {'name': 'Income tax', 'amount': '0.0', 'selected': false},
    {'name': 'Other deduction', 'amount': '0.0', 'selected': false},
  ];

  static const List<Map<String, dynamic>> defaultAllowanceItems = [
    {'name': 'Transport allowance', 'amount': '0.0', 'selected': true},
    {'name': 'Meal allowance', 'amount': '0.0', 'selected': true},
    {'name': 'Other allowance', 'amount': '0.0', 'selected': false},
  ];
}
