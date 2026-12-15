/// 美国地区薪资设定预设扣项 / 津贴（种子数据）。
///
/// 命名用语来自常见美国工资单 / IRS·FICA 扣项与 BLS ECEC 补充薪酬分类，
/// 不是把其他地区项目直接翻译过来。
///
/// `selected: true`：进入管理页时默认勾选（仍可由用户取消）。
class UsDefaultSalaryItems {
  UsDefaultSalaryItems._();

  /// 扣项：工资单上常见的 mandatory + 高渗透率 voluntary。
  ///
  /// 参考：
  /// - IRS / FICA：Federal income tax、Social Security、Medicare
  /// - ADP / 常见 pay stub：State income tax、Health insurance、401(k)
  /// - 其余为常见可选扣项，默认不勾选
  static const List<Map<String, dynamic>> defaultDeductionItems = [
    // —— 法定 / 几乎人人都会遇到 ——
    {'name': 'Federal Income Tax', 'amount': '0.0', 'selected': true},
    {'name': 'Social Security', 'amount': '0.0', 'selected': true},
    {'name': 'Medicare', 'amount': '0.0', 'selected': true},
    // 部分州无州税，但仍是多数人工资单上的常见行
    {'name': 'State Income Tax', 'amount': '0.0', 'selected': true},
    // —— 自愿但很常见（员工自付部分） ——
    {'name': 'Health Insurance', 'amount': '0.0', 'selected': true},
    {'name': '401(k)', 'amount': '0.0', 'selected': true},
    // —— 常见可选，默认不勾 ——
    {'name': 'Dental Insurance', 'amount': '0.0', 'selected': false},
    {'name': 'Vision Insurance', 'amount': '0.0', 'selected': false},
    {'name': 'HSA Contribution', 'amount': '0.0', 'selected': false},
    {'name': 'FSA Contribution', 'amount': '0.0', 'selected': false},
    {'name': 'Roth 401(k)', 'amount': '0.0', 'selected': false},
    {'name': 'Life Insurance', 'amount': '0.0', 'selected': false},
    {'name': 'Disability Insurance', 'amount': '0.0', 'selected': false},
    {'name': 'Union Dues', 'amount': '0.0', 'selected': false},
    {'name': 'Wage Garnishment', 'amount': '0.0', 'selected': false},
  ];

  /// 津贴 / 加项：相对底薪额外计入收入的现金项。
  ///
  /// 参考 BLS ECEC supplemental pay（bonus、shift differential）
  /// 以及美国工资单上常见的 commission、报销类 stipend。
  /// Tips 已有按次记录字段；月薪津贴里用「工资单调整」避免和 Σ tip 重复计算。
  static const List<Map<String, dynamic>> defaultAllowanceItems = [
    // —— 常见加项，默认勾选 ——
    {'name': 'Bonus', 'amount': '0.0', 'selected': true},
    {'name': 'Commission', 'amount': '0.0', 'selected': true},
    {'name': 'Shift Differential', 'amount': '0.0', 'selected': true},
    // —— 可选 ——
    {'name': 'Holiday Pay', 'amount': '0.0', 'selected': false},
    {
      'name': 'Tips (paycheck adjustment)',
      'amount': '0.0',
      'selected': false,
    },
    {'name': 'Mileage Reimbursement', 'amount': '0.0', 'selected': false},
    {'name': 'Meal Allowance', 'amount': '0.0', 'selected': false},
    {'name': 'Cell Phone Stipend', 'amount': '0.0', 'selected': false},
    {'name': 'Uniform Allowance', 'amount': '0.0', 'selected': false},
    {'name': 'Hazard Pay', 'amount': '0.0', 'selected': false},
  ];
}
