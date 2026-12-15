/// 泰国地区薪资设定预设扣项 / 津贴（种子数据，非 UI 文案）。
class ThDefaultSalaryItems {
  ThDefaultSalaryItems._();

  static const List<Map<String, dynamic>> defaultDeductionItems = [
    {'name': 'ประกันสังคม (ลูกจ้าง)', 'amount': '0.0', 'selected': true},
    {'name': 'ภาษีเงินได้หัก ณ ที่จ่าย', 'amount': '0.0', 'selected': false},
    {'name': 'กองทุนสำรองเลี้ยงชีพ', 'amount': '0.0', 'selected': false},
    {'name': 'ค่าธรรมเนียมสหภาพ', 'amount': '0.0', 'selected': false},
    {'name': 'หักเงินยืม', 'amount': '0.0', 'selected': false},
  ];

  static const List<Map<String, dynamic>> defaultAllowanceItems = [
    {'name': 'ค่าเดินทาง', 'amount': '0.0', 'selected': true},
    {'name': 'ค่าอาหาร', 'amount': '0.0', 'selected': true},
    {'name': 'เบี้ยขยัน', 'amount': '0.0', 'selected': true},
    {'name': 'ค่าครองชีพ', 'amount': '0.0', 'selected': false},
    {'name': 'ค่ากะ/ค่ากะกลางคืน', 'amount': '0.0', 'selected': false},
    {'name': 'ค่าตำแหน่ง', 'amount': '0.0', 'selected': false},
  ];
}
