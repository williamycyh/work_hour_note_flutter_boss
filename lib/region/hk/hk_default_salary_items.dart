/// 香港地区薪资设定预设扣项 / 津贴（种子数据，非 UI 文案）。
///
/// 扣项依据积金局强制供款规则；津贴为实务常见项（非法定必发），
/// 仅作配置入口，金额由用户自行填写。
/// 参考：https://www.mpfa.org.hk/mpf-system/mandatory-contributions/employees
class HkDefaultSalaryItems {
  HkDefaultSalaryItems._();

  /// 扣项：法定仅强积金雇员供款必从工资扣；其余为实务常见可选扣项，金额由用户配置。
  /// 薪俸税不按月代扣，故不列入。
  static const List<Map<String, dynamic>> defaultDeductionItems = [
    {'name': '強積金（僱員供款）', 'amount': '0.0', 'selected': true},
    {'name': '自願性強積金供款', 'amount': '0.0', 'selected': false},
    {'name': '醫療保險（僱員部分）', 'amount': '0.0', 'selected': false},
    {'name': '工會會費', 'amount': '0.0', 'selected': false},
    {'name': '預支薪金償還', 'amount': '0.0', 'selected': false},
    {'name': '員工貸款償還', 'amount': '0.0', 'selected': false},
    {'name': '宿舍租金', 'amount': '0.0', 'selected': false},
  ];

  /// 津贴：常见合约项种子，默认金额 0，由用户配置。
  static const List<Map<String, dynamic>> defaultAllowanceItems = [
    {'name': '交通津貼', 'amount': '0.0', 'selected': true},
    {'name': '膳食津貼', 'amount': '0.0', 'selected': true},
    {'name': '全勤獎', 'amount': '0.0', 'selected': true},
    {'name': '房屋津貼', 'amount': '0.0', 'selected': false},
    {'name': '手機津貼', 'amount': '0.0', 'selected': false},
    {'name': '輪班津貼', 'amount': '0.0', 'selected': false},
    {'name': '夜班津貼', 'amount': '0.0', 'selected': false},
    {'name': '職務津貼', 'amount': '0.0', 'selected': false},
  ];
}
