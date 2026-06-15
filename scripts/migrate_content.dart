import 'dart:convert';
import 'dart:io';

void main() async {
  final file = File('assets/content.json');
  final String jsonStr = await file.readAsString();
  final List<dynamic> oldData = jsonDecode(jsonStr);

  final List<Map<String, dynamic>> newData = [];

  // Existing quotes (50 items)
  // Index 0 maps to 2026-04-29 so that Index 47 is 2026-06-15 (today)
  final startDate = DateTime(2026, 4, 29);

  for (int i = 0; i < oldData.length; i++) {
    final item = oldData[i];
    final date = startDate.add(Duration(days: i));
    final dateStr = "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";

    final content = (item['lines'] as List).join('\n\n');

    newData.add({
      "date": dateStr,
      "category": (item['category'] as String).toLowerCase(),
      "tags": [],
      "content": content,
    });
  }

  // New quotes
  final newQuotes = [
    {
      "date": "2026-06-18",
      "category": "wonder",
      "tags": ["books", "unknown stories", "connection"],
      "content": "അളിയാ,\n\nനമ്മൾ വായിക്കുന്ന അതേ പുസ്തകം\n\nലോകത്ത് വേറെ എവിടെയോ ഒരാൾ\n\nഇപ്പോൾ വായിക്കുന്നുണ്ടാകും."
    },
    {
      "date": "2026-06-19",
      "category": "smile",
      "tags": ["roads", "human habits", "everyday absurdities"],
      "content": "അളിയാ,\n\nവഴി തെറ്റുമ്പോൾ നമ്മൾ ആദ്യം ചെയ്യുന്നത്\n\nവണ്ടിയിലെ പാട്ടിന്റെ ശബ്ദം\n\nകുറയ്ക്കുക എന്നതാണ്."
    },
    {
      "date": "2026-06-20",
      "category": "continue",
      "tags": ["one step", "ordinary progress", "movement"],
      "content": "അളിയാ,\n\nപടികൾ കയറുമ്പോൾ നമ്മൾ മുകളിലേക്കല്ല,\n\nതൊട്ടടുത്ത പടിയിലേക്കാണ്\n\nനോക്കാറുള്ളത്."
    },
    {
      "date": "2026-06-21",
      "category": "perspective",
      "tags": ["memory", "time", "reflection"],
      "content": "അളിയാ,\n\nപഴയ ഫോട്ടോകൾ കാണുമ്പോൾ\n\nനമ്മൾ അതിലെ ആളുകളെ മാത്രമല്ല,\n\nആ സമയത്തെ കൂടിയാണ് ഓർക്കുന്നത്."
    },
    {
      "date": "2026-06-22",
      "category": "relief",
      "tags": ["time pressure", "limits", "evening"],
      "content": "അളിയാ,\n\nഇന്നത്തെ പണി തീർന്നാലും ഇല്ലെങ്കിലും\n\nവൈകുന്നേരമായാൽ\n\nസൂര്യൻ അസ്തമിക്കും."
    },
    {
      "date": "2026-06-23",
      "category": "notice",
      "tags": ["chairs", "everyday objects", "routine"],
      "content": "അളിയാ,\n\nമുറിയിലെ കസേര പലപ്പോഴും ഇരിക്കാനല്ല,\n\nഅലക്കിയ തുണികൾ വെക്കാനാണ്\n\nനമ്മൾ ഉപയോഗിക്കാറുള്ളത്."
    },
    {
      "date": "2026-06-24",
      "category": "perspective",
      "tags": ["rain", "noticing change", "leaves"],
      "content": "അളിയാ,\n\nമഴ പെയ്തു തോരുമ്പോൾ\n\nമരങ്ങളിലെ ഇലകൾക്ക്\n\nപുതിയൊരു പച്ചപ്പ് തോന്നും."
    }
  ];

  newData.addAll(newQuotes);

  // Write formatting with indent
  final encoder = JsonEncoder.withIndent('  ');
  await file.writeAsString(encoder.convert(newData));
  print("Migration complete. Total items: ${newData.length}");
}
