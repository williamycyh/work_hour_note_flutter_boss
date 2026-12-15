/// 印尼地区薪资设定预设扣项 / 津贴（种子数据）。
class IdDefaultSalaryItems {
  IdDefaultSalaryItems._();

  static const List<Map<String, dynamic>> defaultDeductionItems = [
    {'name': 'BPJS Ketenagakerjaan', 'amount': '0.0', 'selected': true},
    {'name': 'BPJS Kesehatan', 'amount': '0.0', 'selected': true},
    {'name': 'PPh 21', 'amount': '0.0', 'selected': false},
    {'name': 'Potongan lain', 'amount': '0.0', 'selected': false},
  ];

  static const List<Map<String, dynamic>> defaultAllowanceItems = [
    {'name': 'Tunjangan transport', 'amount': '0.0', 'selected': true},
    {'name': 'Tunjangan makan', 'amount': '0.0', 'selected': true},
    {'name': 'Tunjangan jabatan', 'amount': '0.0', 'selected': false},
    {'name': 'Tunjangan kehadiran', 'amount': '0.0', 'selected': false},
  ];
}
