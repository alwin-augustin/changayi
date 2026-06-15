import 'dart:io';
import 'dart:convert';

void main() async {
  final file = File('docs/content.md');
  if (!await file.exists()) {
    print('Error: docs/content.md not found');
    return;
  }

  final lines = await file.readAsLines();
  
  String currentCategory = '';
  String currentId = '';
  List<String> currentLines = [];
  
  List<Map<String, dynamic>> observations = [];

  void saveCurrent() {
    if (currentId.isNotEmpty && currentLines.isNotEmpty) {
      observations.add({
        'id': currentId,
        'category': currentCategory,
        'lines': List.from(currentLines),
      });
    }
  }

  for (var line in lines) {
    if (line.startsWith('# ')) {
      currentCategory = line.substring(2).trim();
    } else if (line.startsWith('### ')) {
      saveCurrent();
      currentId = line.substring(4).trim();
      currentLines = [];
    } else if (line.trim() == '---') {
      saveCurrent();
      currentId = '';
      currentLines = [];
    } else {
      final trimmed = line.trim();
      if (trimmed.isNotEmpty && currentId.isNotEmpty && !trimmed.startsWith('#') && !trimmed.startsWith('-')) {
        currentLines.add(trimmed);
      }
    }
  }
  
  // Save the last one if it didn't end with ---
  saveCurrent();

  // De-duplicate if needed
  final uniqueObservations = [];
  final seenIds = <String>{};
  for (var obs in observations) {
    if (!seenIds.contains(obs['id'])) {
      seenIds.add(obs['id']);
      uniqueObservations.add(obs);
    }
  }

  final jsonOutput = JsonEncoder.withIndent('  ').convert(uniqueObservations);
  
  final outDir = Directory('assets');
  if (!await outDir.exists()) {
    await outDir.create();
  }
  
  final outFile = File('assets/content.json');
  await outFile.writeAsString(jsonOutput);
  
  // Successfully parsed uniqueObservations.length observations to assets/content.json
}
