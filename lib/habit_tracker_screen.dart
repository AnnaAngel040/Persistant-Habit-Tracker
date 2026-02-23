import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class HabitTrackerScreen extends StatefulWidget {
  final bool isDarkMode;
  final VoidCallback onToggleTheme;

  const HabitTrackerScreen({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
  });

  @override
  State<HabitTrackerScreen> createState() => _HabitTrackerScreenState();
}

class _HabitTrackerScreenState extends State<HabitTrackerScreen> {
  List<Map<String, dynamic>> habits = [];
  final TextEditingController _controller = TextEditingController();
  bool _isLoading = false;
  DateTime _selectedDate = DateTime.now();

  // NEW: Start with a loading message so the app doesn't crash while waiting for the internet
  String _currentQuote = "Loading inspiring quote..."; 
  bool _isLoadingQuote = false; // To show when a quote is actively fetching

  String _getDateString(DateTime date) {
    return date.toIso8601String().split('T')[0]; 
  }

  @override
  void initState() {
    super.initState();
    _loadHabits();
    _fetchQuote(); // NEW: Fetch a quote from the web when the app opens
  }

  // ==========================================
  // NEW: FETCH QUOTE FROM API
  // ==========================================
  Future<void> _fetchQuote() async {
    setState(() => _isLoadingQuote = true);

    try {
      final url = Uri.parse('https://dummyjson.com/quotes/random');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          // Format the JSON data into a nice string
          _currentQuote = '"${data['quote']}"\n— ${data['author']}';
        });
      } else {
        setState(() {
          _currentQuote = "Could not fetch a new quote right now.";
        });
      }
    } catch (e) {
      // Fallback in case the user has no internet connection
      setState(() {
        _currentQuote = '"Habit is second nature."\n— Offline Mode';
      });
      debugPrint("Quote API Error: $e");
    } finally {
      setState(() => _isLoadingQuote = false);
    }
  }

  Future<void> _loadHabits() async {
    final prefs = await SharedPreferences.getInstance();
    final String? habitsString = prefs.getString('saved_habits');

    if (habitsString != null) {
      final List<dynamic> decodedList = jsonDecode(habitsString);
      setState(() {
        habits = decodedList.map((item) {
          final map = Map<String, dynamic>.from(item);
          if (!map.containsKey('completedDates')) {
             List<String> dates = [];
             if (map['isDone'] == true) {
               dates.add(_getDateString(DateTime.now()));
             }
             map['completedDates'] = dates;
          }
          return map;
        }).toList();
      });
    }
  }

  Future<void> _saveHabits() async {
    final prefs = await SharedPreferences.getInstance();
    final String encodedList = jsonEncode(habits);
    await prefs.setString('saved_habits', encodedList);
  }

  Future<void> _fetchHabitsFromAPI() async {
    setState(() => _isLoading = true);

    try {
      final url = Uri.parse('https://jsonplaceholder.typicode.com/todos?_limit=3');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final List<dynamic> apiData = jsonDecode(response.body);
        String today = _getDateString(DateTime.now());

        setState(() {
          for (var item in apiData) {
            habits.add({
              'title': item['title'],
              'completedDates': item['completed'] ? [today] : <String>[] 
            });
          }
        });
        
        _saveHabits();
      }
    } catch (e) {
      debugPrint("Error: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _addHabit() {
    if (_controller.text.isNotEmpty) {
      setState(() {
        habits.add({'title': _controller.text, 'completedDates': <String>[]});
        _controller.clear();
      });
      _saveHabits();
    }
  }

  void _toggleHabit(int index) {
    setState(() {
      String dateStr = _getDateString(_selectedDate);
      List<dynamic> completedDates = habits[index]['completedDates'] ?? [];

      if (completedDates.contains(dateStr)) {
        completedDates.remove(dateStr);
      } else {
        completedDates.add(dateStr);
      }
      
      habits[index]['completedDates'] = completedDates;
    });
    _saveHabits();
  }

  void _deleteHabit(int index) {
    setState(() {
      habits.removeAt(index);
    });
    _saveHabits();
  }

  @override
  Widget build(BuildContext context) {
    String selectedDateStr = _getDateString(_selectedDate);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Persistent Habit Tracker"),
        actions: [
          IconButton(
            icon: Icon(widget.isDarkMode ? Icons.light_mode : Icons.dark_mode),
            tooltip: "Toggle Theme",
            onPressed: widget.onToggleTheme,
          ),
          IconButton(
            icon: const Icon(Icons.cloud_download),
            tooltip: "Fetch from API",
            onPressed: _fetchHabitsFromAPI,
          )
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            if (_isLoading) const LinearProgressIndicator(), 
            
            // THE QUOTE BOX
            InkWell(
              onTap: _isLoadingQuote ? null : _fetchQuote, // Prevent spam-clicking
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24.0),
                margin: const EdgeInsets.all(16.0),
                decoration: BoxDecoration(
                  color: widget.isDarkMode ? Colors.teal.shade900 : Colors.teal.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: _isLoadingQuote
                      // Show a tiny spinner while fetching
                      ? SizedBox(
                          height: 20, 
                          width: 20, 
                          child: CircularProgressIndicator(
                            strokeWidth: 2, 
                            color: widget.isDarkMode ? Colors.teal.shade100 : Colors.teal
                          )
                        )
                      : Text(
                          _currentQuote,
                          key: ValueKey(_currentQuote), // Helps AnimatedSwitcher know the text changed
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 16, 
                            fontStyle: FontStyle.italic, 
                            color: widget.isDarkMode ? Colors.teal.shade100 : Colors.teal
                          ),
                        ),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      decoration: const InputDecoration(
                        hintText: "Enter a habit",
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton(
                    onPressed: _addHabit,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text("Add"),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 16),
            
            Text(
              "Habits for $selectedDateStr", 
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),

            habits.isEmpty
                ? const Padding(
                    padding: EdgeInsets.all(32.0),
                    child: Text("No habits saved. Add one or tap the cloud!"),
                  )
                : ListView.builder(
                    shrinkWrap: true, 
                    physics: const NeverScrollableScrollPhysics(), 
                    itemCount: habits.length,
                    itemBuilder: (context, index) {
                      String title = habits[index]['title'] ?? 'Unknown Habit';
                      List<dynamic> completedDates = habits[index]['completedDates'] ?? [];
                      bool isDone = completedDates.contains(selectedDateStr);

                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        child: ListTile(
                          leading: Checkbox(
                            value: isDone,
                            onChanged: (val) => _toggleHabit(index),
                          ),
                          title: Text(
                            title,
                            style: TextStyle(
                              decoration: isDone ? TextDecoration.lineThrough : null,
                              color: isDone 
                                  ? Colors.grey 
                                  : (widget.isDarkMode ? Colors.white : Colors.black),
                            ),
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _deleteHabit(index),
                          ),
                        ),
                      );
                    },
                  ),

            const Divider(height: 40, thickness: 2, indent: 16, endIndent: 16),

            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Overview",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(color: widget.isDarkMode ? Colors.grey.shade800 : Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: CalendarDatePicker(
                  initialDate: _selectedDate, 
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2030),
                  onDateChanged: (DateTime date) {
                    setState(() {
                      _selectedDate = date;
                      // NEW: Fetch a fresh quote whenever you tap a new day
                      _fetchQuote(); 
                    });
                  },
                ),
              ),
            ),
            
            const SizedBox(height: 40), 
          ],
        ),
      ),
    );
  }
}