/// 台灣地區薪資設定預設扣項 / 津貼（種子資料，非 UI 文案）。
class TwDefaultSalaryItems {
  TwDefaultSalaryItems._();

  static const List<Map<String, dynamic>> defaultDeductionItems = [
    {'name': '勞保費', 'amount': '0.0', 'selected': true},
    {'name': '福利金', 'amount': '0.0', 'selected': true},
    {'name': '工會會費', 'amount': '0.0', 'selected': true},
    {'name': '健保費', 'amount': '0.0', 'selected': false},
    {'name': '補充保費', 'amount': '0.0', 'selected': false},
    {'name': '團保', 'amount': '0.0', 'selected': false},
    {'name': '所得稅扣繳', 'amount': '0.0', 'selected': false},
  ];

  static const List<Map<String, dynamic>> defaultAllowanceItems = [
    {'name': '伙食津貼', 'amount': '0.0', 'selected': true},
    {'name': '交通津貼', 'amount': '0.0', 'selected': true},
    {'name': '全勤獎金', 'amount': '0.0', 'selected': true},
    {'name': '工會補助', 'amount': '0.0', 'selected': false},
    {'name': '職務加給', 'amount': '0.0', 'selected': false},
    {'name': '行政加給', 'amount': '0.0', 'selected': false},
    {'name': '油資補助', 'amount': '0.0', 'selected': false},
    {'name': '輪班津貼', 'amount': '0.0', 'selected': false},
    {'name': '夜班津貼', 'amount': '0.0', 'selected': false},
    {'name': '退回健保加項', 'amount': '0.0', 'selected': false},
  ];
}
