import 'dart:io';
import 'dart:convert';
import 'package:ecommerce/features/products/products_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path_provider/path_provider.dart';

class ProductDetailPage extends StatefulWidget {
  final Map<String, dynamic> product;

  const ProductDetailPage({super.key, required this.product});

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  late String _productId;
  List<dynamic> postComments = [];
  late ListProductBloc commentBloc;
  final TextEditingController _commentController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _productId = widget.product['id']?.toString() ?? 'unknown';
    commentBloc = BlocProvider.of<ListProductBloc>(context);
    commentBloc.add(FetchComments());
    _loadLocalComments();
  }

  Future<void> _loadLocalComments() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/comments.json');

      if (await file.exists()) {
        final contents = await file.readAsString();
        final List<dynamic> localComments = jsonDecode(contents);
        setState(() {
          postComments.addAll(
            localComments.where((c) => c['postId'] == widget.product['id']),
          );
        });
      }
    } catch (e) {
      print('Error loading local comments: $e');
    }
  }

  Future<void> _saveNewComment() async {
    if (_commentController.text.trim().isEmpty) return;

    final newComment = {
      "postId": widget.product['id'],
      "id": postComments.isEmpty ? 1 : postComments.last['id'] + 1,
      "name": "You",
      "email": "you@example.com",
      "body": _commentController.text.trim(),
    };

    try {
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/comments.json');

      List<dynamic> existingComments = [];
      if (await file.exists()) {
        final contents = await file.readAsString();
        existingComments = jsonDecode(contents);
      }

      existingComments.add(newComment);
      await file.writeAsString(jsonEncode(existingComments), flush: true);

      setState(() {
        postComments.add(newComment);
        _commentController.clear();
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Comment saved locally')));
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Failed to save comment')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final user = product['user'] ?? {};

    return Scaffold(
      appBar: AppBar(title: Text('Product Detail')),
      body: BlocListener<ListProductBloc, ListProductState>(
        listener: (context, state) {
          if (state is ListCommentsLoaded) {
            setState(() {
              postComments =
                  state.comments
                      .where((comment) => comment['postId'] == product['id'])
                      .toList();
            });
          }
        },
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    height: 200,
                    width: double.infinity,
                    color: Colors.grey[300],
                    alignment: Alignment.center,
                    child: Text(
                      'Product ${product['id']}',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Product info
                Text(
                  product['title'] ?? '',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(product['body'] ?? ''),
                const SizedBox(height: 16),

                // User info
                const Text(
                  'User Info:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text('Name: ${user['name'] ?? ''}'),
                Text('Username: ${user['username'] ?? ''}'),
                Text('Email: ${user['email'] ?? ''}'),
                Text('Phone: ${user['phone'] ?? ''}'),
                if (user['address'] != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Address: ${user['address']['street'] ?? ''}, ${user['address']['suite'] ?? ''}, ${user['address']['city'] ?? ''}, ${user['address']['zipcode'] ?? ''}',
                  ),
                ],
                if (user['company'] != null) ...[
                  const SizedBox(height: 4),
                  Text('Company: ${user['company']['name'] ?? ''}'),
                  Text('CatchPhrase: ${user['company']['catchPhrase'] ?? ''}'),
                  Text('BS: ${user['company']['bs'] ?? ''}'),
                ],

                const SizedBox(height: 16),

                // Comments
                const Text(
                  'Comments',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                if (postComments.isEmpty)
                  const Text('No comments yet.')
                else
                  ...postComments.map(
                    (comment) => Card(
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              comment['name'] ?? '',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              comment['email'] ?? '',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(comment['body'] ?? ''),
                          ],
                        ),
                      ),
                    ),
                  ),

                const SizedBox(height: 16),
                const Text(
                  'Add a Comment',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _commentController,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    hintText: 'Write your comment...',
                  ),
                  maxLines: 3,
                ),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: _saveNewComment,
                  child: const Text('Submit Comment'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
