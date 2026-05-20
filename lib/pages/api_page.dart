import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiPage extends StatelessWidget {
  const ApiPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Explore', style: TextStyle(color: Colors.black87)),
          backgroundColor: Colors.white,
          iconTheme: const IconThemeData(color: Colors.black87),
          elevation: 1,
          bottom: const TabBar(
            labelColor: Colors.pink,
            unselectedLabelColor: Colors.grey,
            indicatorColor: Colors.pink,
            isScrollable: true,
            tabs: [
              Tab(text: 'Posts'),
              Tab(text: 'Albums'),
              Tab(text: 'Todos'),
              Tab(text: 'Users'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _ApiListWidget(endpoint: 'posts'),
            _ApiListWidget(endpoint: 'albums'),
            _ApiListWidget(endpoint: 'todos'),
            _ApiListWidget(endpoint: 'users'),
          ],
        ),
      ),
    );
  }
}

class _ApiListWidget extends StatefulWidget {
  final String endpoint;

  const _ApiListWidget({Key? key, required this.endpoint}) : super(key: key);

  @override
  State<_ApiListWidget> createState() => _ApiListWidgetState();
}

class _ApiListWidgetState extends State<_ApiListWidget> {
  List<dynamic> _data = [];
  bool _isLoading = true;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    try {
      String url = 'https://jsonplaceholder.typicode.com/${widget.endpoint}';

      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        if (mounted) {
          setState(() {
            _data = json.decode(response.body);
            _isLoading = false;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _error = 'Failed to load data: ${response.statusCode}';
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Error fetching data: $e';
          _isLoading = false;
        });
      }
    }
  }

  Widget _buildItem(dynamic item) {
    if (widget.endpoint == 'posts') {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(item['title'].toString().toUpperCase(), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
            const SizedBox(height: 8),
            Text(item['body'].toString(), style: TextStyle(fontSize: 14, color: Colors.grey[700], height: 1.4)),
          ],
        ),
      );
    } else if (widget.endpoint == 'albums') {
      return ListTile(
        leading: const Icon(Icons.photo_album, color: Colors.pink, size: 30),
        title: Text(item['title'].toString().toUpperCase(), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AlbumPhotosPage(albumTitle: item['title'].toString()),
            ),
          );
        },
      );
    } else if (widget.endpoint == 'todos') {
      bool isCompleted = item['completed'] == true;
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(isCompleted ? Icons.check_circle : Icons.radio_button_unchecked, color: isCompleted ? Colors.green : Colors.grey),
            const SizedBox(width: 12),
            Expanded(
              child: Text(item['title'].toString(), style: TextStyle(fontSize: 15, decoration: isCompleted ? TextDecoration.lineThrough : null, color: isCompleted ? Colors.grey : Colors.black87)),
            ),
          ],
        ),
      );
    } else if (widget.endpoint == 'users') {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.person, color: Colors.pink, size: 20),
                const SizedBox(width: 8),
                Text(item['name'].toString(), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 8),
            Text('Email: ${item['email']}', style: TextStyle(color: Colors.grey[700])),
            Text('Phone: ${item['phone']}', style: TextStyle(color: Colors.grey[700])),
            Text('Website: ${item['website']}', style: const TextStyle(color: Colors.blue)),
          ],
        ),
      );
    }
    return const SizedBox();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            CircularProgressIndicator(color: Colors.pink),
            SizedBox(height: 16),
            Text('Loading data...', style: TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }

    if (_error.isNotEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, color: Colors.red, size: 60),
              const SizedBox(height: 16),
              Text(_error, textAlign: TextAlign.center, style: const TextStyle(color: Colors.red, fontSize: 16)),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () {
                  setState(() {
                    _isLoading = true;
                    _error = '';
                  });
                  _fetchData();
                },
                icon: const Icon(Icons.refresh),
                label: const Text('Coba Lagi'),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.pink, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12)),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _data.length,
      itemBuilder: (context, index) {
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 2,
          child: _buildItem(_data[index]),
        );
      },
    );
  }
}

// Halaman Baru untuk Menampilkan Foto dari Picsum setelah Album diklik
class AlbumPhotosPage extends StatefulWidget {
  final String albumTitle;
  const AlbumPhotosPage({Key? key, required this.albumTitle}) : super(key: key);

  @override
  State<AlbumPhotosPage> createState() => _AlbumPhotosPageState();
}

class _AlbumPhotosPageState extends State<AlbumPhotosPage> {
  List<dynamic> _photos = [];
  bool _isLoading = true;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _fetchPhotos();
  }

  Future<void> _fetchPhotos() async {
    try {
      // Mengambil data dari Picsum API seperti yang diminta
      final response = await http.get(Uri.parse('https://picsum.photos/v2/list?page=2&limit=100'));
      if (response.statusCode == 200) {
        if (mounted) {
          setState(() {
            _photos = json.decode(response.body);
            _isLoading = false;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _error = 'Failed to load photos: ${response.statusCode}';
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Error fetching photos: $e';
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Album Photos', style: TextStyle(color: Colors.black87)),
        backgroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.black87),
        elevation: 1,
      ),
      body: _isLoading
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  CircularProgressIndicator(color: Colors.pink),
                  SizedBox(height: 16),
                  Text('Loading photos...', style: TextStyle(color: Colors.grey)),
                ],
              ),
            )
          : _error.isNotEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, color: Colors.red, size: 60),
                      const SizedBox(height: 16),
                      Text(_error, style: const TextStyle(color: Colors.red)),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _photos.length,
                  itemBuilder: (context, index) {
                    final item = _photos[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                item['download_url'], 
                                width: 80, 
                                height: 80, 
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) => Container(width: 80, height: 80, color: Colors.grey[300], child: const Icon(Icons.image_not_supported)),
                                loadingBuilder: (context, child, loadingProgress) {
                                  if (loadingProgress == null) return child;
                                  return Container(
                                    width: 80, height: 80, color: Colors.grey[100],
                                    child: const Center(child: CircularProgressIndicator(strokeWidth: 2, color: Colors.pink)),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Author: ${item['author']}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 4),
                                  Text('ID: ${item['id']}', style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
