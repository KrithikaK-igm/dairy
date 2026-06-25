import 'package:flutter/material.dart';
import '../database/database_helper.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final title = TextEditingController();
  final content = TextEditingController();
  final search = TextEditingController();

  List<Map<String, dynamic>> diaries = [];

  @override
  void initState() {
    super.initState();
    load();
  }

  @override
  void dispose() {
    title.dispose();
    content.dispose();
    search.dispose();
    super.dispose();
  }

  void load() async {
    final data = await DatabaseHelper.getDiaries();
    setState(() {
      diaries = data;
    });
  }

  void save() async {
    if (title.text.trim().isEmpty || content.text.trim().isEmpty) return;

    await DatabaseHelper.insertDiary({
      'title': title.text.trim(),
      'content': content.text.trim(),
      'date': DateTime.now().toString(),
    });

    title.clear();
    content.clear();
    FocusScope.of(context).unfocus(); // Hides keyboard after saving
    load();
  }

  void searchDiary(String key) async {
    if (key.trim().isEmpty) {
      load();
    } else {
      final data = await DatabaseHelper.searchDiary(key.trim());
      setState(() {
        diaries = data;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("My Diary"),
        elevation: 0,
        backgroundColor: Colors.blue.shade300,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.white, Colors.blue.shade50],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              TextField(
                controller: title,
                decoration: const InputDecoration(
                  labelText: "Title",
                  border: OutlineInputBorder(),
                  filled: true,
                  fillColor: Colors.white70,
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: content,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: "Content",
                  border: OutlineInputBorder(),
                  filled: true,
                  fillColor: Colors.white70,
                ),
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: save,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 45),
                ),
                child: const Text("Save Diary"),
              ),
              const Divider(height: 30, thickness: 1),
              TextField(
                controller: search,
                decoration: const InputDecoration(
                  labelText: "Search",
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(),
                  filled: true,
                  fillColor: Colors.white70,
                ),
                onChanged: searchDiary,
              ),
              const SizedBox(height: 15),
              Expanded(
                child: diaries.isEmpty
                    ? const Center(child: Text("No diary entries found.", style: TextStyle(fontSize: 16, color: Colors.grey)))
                    : ListView.builder(
                        itemCount: diaries.length,
                        itemBuilder: (context, index) {
                          return Card(
                            elevation: 2,
                            margin: const EdgeInsets.symmetric(vertical: 5),
                            child: ListTile(
                              title: Text(
                                diaries[index]['title'] ?? '',
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 4),
                                  Text(diaries[index]['content'] ?? ''),
                                  const SizedBox(height: 4),
                                  Text(
                                    diaries[index]['date'] != null 
                                        ? diaries[index]['date'].toString().substring(0, 16) 
                                        : '',
                                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              )
            ],
          ),
        ),
      ),
    );
  }
}