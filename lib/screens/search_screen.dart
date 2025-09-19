import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/note.dart';
import '../services/database_service.dart';
import 'add_edit_note_screen.dart';

class SearchScreen extends StatefulWidget {
  @override
  _SearchScreenState createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final DatabaseService _databaseService = DatabaseService();
  List<Note> searchResults = [];
  bool isLoading = false;
  bool hasSearched = false;
  String searchType = 'text'; // 'text' или 'date'

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _performSearch() async {
    if (_searchController.text.trim().isEmpty) return;

    setState(() {
      isLoading = true;
      hasSearched = true;
    });

    try {
      List<Note> results = [];

      if (searchType == 'text') {
        results = await _databaseService.searchNotes(
          _searchController.text.trim(),
        );
      } else {
        // Поиск по дате
        try {
          final date = DateFormat(
            'dd.MM.yyyy',
          ).parse(_searchController.text.trim());
          results = await _databaseService.searchNotesByDate(date);
        } catch (e) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Неверный формат даты. Используйте ДД.ММ.ГГГГ'),
            ),
          );
          setState(() {
            isLoading = false;
          });
          return;
        }
      }

      setState(() {
        searchResults = results;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Ошибка поиска: $e')));
    }
  }

  void _clearSearch() {
    setState(() {
      _searchController.clear();
      searchResults.clear();
      hasSearched = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Поиск заметок'),
        actions: [
          if (hasSearched)
            IconButton(icon: Icon(Icons.clear), onPressed: _clearSearch),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: SegmentedButton<String>(
                        segments: [
                          ButtonSegment<String>(
                            value: 'text',
                            label: Text('По тексту'),
                            icon: Icon(Icons.text_fields),
                          ),
                          ButtonSegment<String>(
                            value: 'date',
                            label: Text('По дате'),
                            icon: Icon(Icons.calendar_today),
                          ),
                        ],
                        selected: {searchType},
                        onSelectionChanged: (Set<String> newSelection) {
                          setState(() {
                            searchType = newSelection.first;
                            _searchController.clear();
                            searchResults.clear();
                            hasSearched = false;
                          });
                        },
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          labelText: searchType == 'text'
                              ? 'Поиск по заголовку или содержанию'
                              : 'Дата (ДД.ММ.ГГГГ)',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(
                            searchType == 'text'
                                ? Icons.search
                                : Icons.calendar_today,
                          ),
                          suffixIcon: _searchController.text.isNotEmpty
                              ? IconButton(
                                  icon: Icon(Icons.clear),
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() {});
                                  },
                                )
                              : null,
                        ),
                        onChanged: (value) => setState(() {}),
                        onSubmitted: (_) => _performSearch(),
                        keyboardType: searchType == 'date'
                            ? TextInputType.datetime
                            : TextInputType.text,
                      ),
                    ),
                    SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: _searchController.text.trim().isEmpty
                          ? null
                          : _performSearch,
                      child: isLoading
                          ? SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Icon(Icons.search),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(child: _buildSearchResults()),
        ],
      ),
    );
  }

  Widget _buildSearchResults() {
    if (!hasSearched) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              searchType == 'text'
                  ? 'Введите текст для поиска'
                  : 'Введите дату в формате ДД.ММ.ГГГГ',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    if (isLoading) {
      return Center(child: CircularProgressIndicator());
    }

    if (searchResults.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'Заметки не найдены',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
            SizedBox(height: 8),
            Text(
              'Попробуйте изменить запрос',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: searchResults.length,
      itemBuilder: (context, index) {
        final note = searchResults[index];
        return Card(
          margin: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: ListTile(
            title: Text(
              note.title,
              style: TextStyle(fontWeight: FontWeight.bold),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  note.content,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 4),
                Text(
                  DateFormat('dd.MM.yyyy HH:mm').format(note.createdDate),
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
            trailing: Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => AddEditNoteScreen(note: note),
                ),
              ).then((_) {
                Navigator.pop(context, true);
              });
            },
          ),
        );
      },
    );
  }
}
