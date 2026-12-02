
import 'package:flutter/material.dart';
import 'admin_add_book_page.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final GlobalKey<NavigatorState> _libraryNavigatorKey =
    GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://kwtjuwkbdlyewhnorizp.supabase.co',
    publishableKey: 'sb_publishable_i12wCIn739J8rs0TCx-PAg_MYap-yBY',
  );

  Supabase.instance.client.auth.onAuthStateChange.listen(
    (data) {
      if (data.event == AuthChangeEvent.passwordRecovery) {
        _libraryNavigatorKey.currentState?.push(
          MaterialPageRoute(
            builder: (context) => const ResetPasswordPage(),
          ),
        );
      }
    },
    onError: (error, stackTrace) {
      debugPrint('Authentication event error: $error');
    },
  );

  runApp(const SitaguLibraryApp());
}

class SitaguLibraryApp extends StatelessWidget {
  const SitaguLibraryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: _libraryNavigatorKey,
      debugShowCheckedModeBanner: false,
      title: 'Sitagu Buddhist Academy Digital Library',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF174B3A),
        ),
        scaffoldBackgroundColor: const Color(0xFFF7F8F5),
      ),
      home: const LibraryHomePage(),
    );
  }
}

class LibraryHomePage extends StatelessWidget {
  const LibraryHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF174B3A),
        foregroundColor: Colors.white,
        title: const Text(
          'SITAGU DIGITAL LIBRARY',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 17,
          ),
        ),
        
actions: [
  IconButton(
    onPressed: () {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const AdminLoginPage(),
        ),
      );
    },
    icon: const Icon(Icons.account_circle_outlined),
  ),
],

      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF174B3A),
                    Color(0xFF26745A),
                  ],
                  ),
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Welcome to',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 16,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Sitagu Buddhist Academy',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Digital Library',
                    style: TextStyle(
                      color: Color(0xFFFFD98A),
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 15),
                  Text(
                    'A place for knowledge, wisdom and learning.',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            const Text(
              'Search Library',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            TextField(
              decoration: InputDecoration(
                hintText: 'Search books, authors and subjects...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),

            const SizedBox(height: 28),

            const Text(
              'Library Categories',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),

            Wrap(
  spacing: 12,
  runSpacing: 12,
  children: [
                CategoryCard(
                  icon: Icons.menu_book,
                  title: 'Pali Books',
                ),
                CategoryCard(
                  icon: Icons.auto_stories,
                  title: 'Buddhist Studies',
                ),
                CategoryCard(
                  icon: Icons.language,
                  title: 'English Books',
                ),
                CategoryCard(
                  icon: Icons.history_edu,
                  title: 'Research Papers',
                ),
              ],
            ),

            const SizedBox(height: 28),

            const Text(
              'Featured Collection',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
              ),
              child: const Column(
                children: [
                  Icon(
                    Icons.library_books,
                    size: 48,
                    color: Color(0xFF26745A),
                  ),
                  SizedBox(height: 10),
                  Text(
                    'Books and Learning Resources',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Your digital library collection will appear here.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            const Center(
              child: Text(
                'Sitagu Buddhist Academy',
                style: TextStyle(
                  color: Colors.grey,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(height: 15),
          ],
        ),
      ),
    );
  }
}

class CategoryBooksPage extends StatefulWidget {
  final String title;

  const CategoryBooksPage({
    super.key,
    required this.title,
  });

  @override
  State<CategoryBooksPage> createState() =>
      _CategoryBooksPageState();
}

class _CategoryBooksPageState extends State<CategoryBooksPage> {
  late Future<List<Map<String, String>>> _booksFuture;

  @override
  void initState() {
    super.initState();
    _booksFuture = _loadBooks();
  }

  Future<List<Map<String, String>>> _loadBooks() async {
    final response = await Supabase.instance.client
        .from('books')
        .select()
        .eq('category', widget.title)
        .eq('is_published', true)
        .order('created_at', ascending: false);

    return response.map<Map<String, String>>((book) {
      return {
        'name': (book['title'] ?? 'Untitled').toString(),
        'author': (book['author'] ?? 'Unknown Author').toString(),
        'type': (book['category'] ?? '').toString(),
        'pdfUrl': (book['pdf_url'] ?? book['storage_path'] ?? '').toString(),
        'description': (book['description'] ?? '').toString(),
      };
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF174B3A),
        foregroundColor: Colors.white,
        title: Text(widget.title),
      ),
      body: FutureBuilder<List<Map<String, String>>>(
        future: _booksFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: Color(0xFF26745A),
              ),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'Unable to load books.\n${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final books = snapshot.data ?? [];

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                widget.title,
                style: const TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF174B3A),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${books.length} books',
                style: const TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 18),

              if (books.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(30),
                    child: Text('No books available yet.'),
                  ),
                ),

              ...books.map((book) {
                return Card(
                  color: Colors.white,
                  elevation: 2,
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => BookDetailPage(
                            book: book,
                          ),
                        ),
                      );
                    },
                    contentPadding: const EdgeInsets.all(12),
                    leading: Container(
                      width: 52,
                      height: 65,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE4F0E9),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.menu_book,
                        size: 32,
                        color: Color(0xFF26745A),
                      ),
                    ),
                    title: Text(
                      book['name']!,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 7),
                      child: Text(
                        'Author: ${book['author']}\n'
                        'Type: ${book['type']}',
                      ),
                    ),
                    isThreeLine: true,
                  ),
                );
              }),

              const SizedBox(height: 15),
              const Center(
                child: Text(
                  'Sitagu Buddhist Academy Digital Library',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class CategoryCard extends StatelessWidget {
  final IconData icon;
  final String title;

  const CategoryCard({
    super.key,
    required this.icon,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 155,
      height: 125,
      child: Card(
        color: Colors.white,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    CategoryBooksPage(title: title),
              ),
            );
          },
          child:Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 35,
                  color: const Color(0xFF26745A),
                ),
                const SizedBox(height: 10),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class BookDetailPage extends StatelessWidget {
  final Map<String, String> book;

  const BookDetailPage({
    super.key,
    required this.book,
  });

  @override
  Widget build(BuildContext context) {
    final name = book['name'] ?? 'Unknown Book';
    final author = book['author'] ?? 'Unknown Author';
    final type = book['type'] ?? 'Not specified';
    final pdfUrl = book['pdfUrl'];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF174B3A),
        foregroundColor: Colors.white,
        title: const Text('Book Details'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 150,
                height: 190,
                decoration: BoxDecoration(
                  color: const Color(0xFFE4F0E9),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Icon(
                  Icons.menu_book,
                  size: 90,
                  color: Color(0xFF26745A),
                ),
              ),
            ),
            const SizedBox(height: 25),
            Center(
              child: Text(
                name,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF174B3A),
                ),
              ),
            ),
            const SizedBox(height: 25),
            const Text(
              'Book Information',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 15),
            _detailRow('Book Title', name),
            _detailRow('Author', author),
            _detailRow('Category', type),
            _detailRow('Language', 'Pali / English'),
            const SizedBox(height: 25),
            const Text(
              'About This Book',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              '$name is part of the digital library collection '
              'of Sitagu Buddhist Academy.',
              style: const TextStyle(
                fontSize: 15,
                height: 1.7,
              ),
            ),

            const SizedBox(height: 25),
            if (pdfUrl != null)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF174B3A),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.all(18),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.picture_as_pdf, size: 25),
                  label: const Text(
                    'Read PDF',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => PdfReaderPage(
                          pdfUrl: pdfUrl,
                          bookName: name,
                        ),
                      ),
                    );
                  },
                ),
              )
            else
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: const Color(0xFFE4F0E9),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Column(
                  children: [
                    Icon(
                      Icons.picture_as_pdf,
                      size: 42,
                      color: Color(0xFF26745A),
                    ),
                    SizedBox(height: 10),
                    Text(
                      'PDF Book',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'PDF file will be available soon.',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 105,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xFF174B3A),
              ),
            ),
          ),
          Expanded(
            child: Text(value),
          ),
        ],
      ),
    );
  }
}
class PdfReaderPage extends StatelessWidget {
  final String pdfUrl;
  final String bookName;

  const PdfReaderPage({
    super.key,
    required this.pdfUrl,
    required this.bookName,
  });

  @override
  Widget build(BuildContext context) {
    final cleanPdfUrl = pdfUrl.trim();

    final parsedUri = Uri.tryParse(cleanPdfUrl);

    final resolvedPdfUrl = cleanPdfUrl.isEmpty
        ? ''
        : (parsedUri != null &&
                parsedUri.hasAuthority &&
                (parsedUri.scheme == 'https' ||
                    parsedUri.scheme == 'http'))
            ? cleanPdfUrl
            : Supabase.instance.client.storage
                .from('books')
                .getPublicUrl(cleanPdfUrl);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF174B3A),
        foregroundColor: Colors.white,
        title: Text(
          bookName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: resolvedPdfUrl.isEmpty
          ? const Center(
              child: Text('PDF ဖိုင်လမ်းကြောင်း မတွေ့ပါ။'),
            )
          : PdfViewer.uri(
              Uri.parse(resolvedPdfUrl),
            ),
    );
  }
}
class AdminLoginPage extends StatefulWidget {
  const AdminLoginPage({super.key});

  @override
  State<AdminLoginPage> createState() => _AdminLoginPageState();
}

class _AdminLoginPageState extends State<AdminLoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _loading = false;
  bool _obscurePassword = true;

  
Future<void> _sendPasswordReset() async {
  final email = _emailController.text.trim();

  if (email.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Please enter your email address first.'),
      ),
    );
    return;
  }

  setState(() => _loading = true);

  try {
    await Supabase.instance.client.auth.resetPasswordForEmail(
      email,
      redirectTo: 'sitagulibrary://login-callback',
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Password reset link ကို Email သို့ ပို့ပြီးပါပြီ။'),
      ),
    );
  } catch (e) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Reset link ပို့မရပါ: $e')),
    );
  } finally {
    if (mounted) setState(() => _loading = false);
  }
}

Future<void> _login() async {
  if (_emailController.text.trim().isEmpty ||
      _passwordController.text.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Please enter email and password.'),
      ),
    );
    return;
  }

  setState(() => _loading = true);

  try {
    final supabase = Supabase.instance.client;

    await supabase.auth.signInWithPassword(
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );

    final isSuperAdmin = await supabase.rpc(
      'has_role',
      params: {'required_role': 'super_admin'},
    );

    final isLibrarian = await supabase.rpc(
      'has_role',
      params: {'required_role': 'librarian'},
    );

    final isEditor = await supabase.rpc(
      'has_role',
      params: {'required_role': 'editor'},
    );

    if (!mounted) return;

    if (isSuperAdmin == true) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const SuperAdminDashboardPage(),
        ),
      );
    } else if (isLibrarian == true) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const AdminDashboardPage(),
        ),
      );
    } else if (isEditor == true) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const EditorDashboardPage(),
        ),
      );
    } else {
      await supabase.auth.signOut();

      throw Exception(
        'This account has no authorized library role.',
      );
    }
  } catch (e) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Login failed: $e')),
    );
  } finally {
    if (mounted) {
      setState(() => _loading = false);
    }
  }
}


  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Login'),
        backgroundColor: const Color(0xFF174B3A),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.admin_panel_settings,
              size: 75,
              color: Color(0xFF174B3A),
            ),
            const SizedBox(height: 25),
            TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Admin Email',
                prefixIcon: Icon(Icons.email),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 18),
            TextField(
              controller: _passwordController,
              obscureText: _obscurePassword,
              decoration: InputDecoration(
                labelText: 'Password',
                prefixIcon: const Icon(Icons.lock),
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility
                        : Icons.visibility_off,
                  ),
                  onPressed: () {
                    setState(() {
                      _obscurePassword = !_obscurePassword;
                    });
                  },
                ),
              ),
            ),
            const SizedBox(height: 25),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _loading ? null : _login,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF174B3A),
                  foregroundColor: Colors.white,
                ),
                child: _loading
                    ? const CircularProgressIndicator(
                        color: Colors.white,
                      )
                    : const Text('LOGIN'),
              ),
            ),
            TextButton(
              onPressed: _loading ? null : _sendPasswordReset,
              child: const Text('Forgot Password?'),
            ),
          ],
        ),
      ),
    );
  }
}


class ResetPasswordPage extends StatefulWidget {
  const ResetPasswordPage({super.key});

  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _loading = false;
  bool _obscurePassword = true;

  Future<void> _updatePassword() async {
    final password = _passwordController.text;
    final confirm = _confirmController.text;

    if (password.length < 8) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password must be at least 8 characters.')),
      );
      return;
    }

    if (password != confirm) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Passwords do not match.')),
      );
      return;
    }

    setState(() => _loading = true);

    try {
      await Supabase.instance.client.auth.updateUser(
        UserAttributes(password: password),
      );

      await Supabase.instance.client.auth.signOut();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password changed successfully. Please log in again.')),
      );

      Navigator.of(context).popUntil((route) => route.isFirst);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Password update failed: $e')),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Set New Password'),
        backgroundColor: const Color(0xFF174B3A),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.lock_reset, size: 70, color: Color(0xFF174B3A)),
            const SizedBox(height: 24),
            TextField(
              controller: _passwordController,
              obscureText: _obscurePassword,
              decoration: const InputDecoration(
                labelText: 'New Password',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.lock),
              ),
            ),
            const SizedBox(height: 18),
            TextField(
              controller: _confirmController,
              obscureText: _obscurePassword,
              decoration: const InputDecoration(
                labelText: 'Confirm New Password',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.lock_outline),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _loading ? null : _updatePassword,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF174B3A),
                  foregroundColor: Colors.white,
                ),
                child: _loading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('CHANGE PASSWORD'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SuperAdminDashboardPage extends StatefulWidget {
  const SuperAdminDashboardPage({super.key});

  @override
  State<SuperAdminDashboardPage> createState() =>
      _SuperAdminDashboardPageState();
}

class _SuperAdminDashboardPageState
    extends State<SuperAdminDashboardPage> {
  bool _loading = true;
  List<Map<String, dynamic>> _books = [];

  @override
  void initState() {
    super.initState();
    _loadPendingBooks();
  }

  Future<void> _loadPendingBooks() async {
    try {
      final data = await Supabase.instance.client
          .from('books')
          .select(
  'id, title, author, category, description, status, created_at, pdf_url, storage_path, review_note',
)
          .eq('status', 'pending_admin')
          .eq('is_published', false)
          .order('created_at', ascending: false);

      if (!mounted) return;

      setState(() {
        _books = List<Map<String, dynamic>>.from(data);
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('စာအုပ်များ ရယူမရပါ: $e')),
      );
    }
  }
    Future<void> _publishBook(String bookId) async {
    try {
      final result = await Supabase.instance.client.rpc(
        'super_admin_approve_book',
        params: {'p_book_id': bookId},
      );

      if (!mounted) return;

      if (result == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('စာအုပ်ကို အောင်မြင်စွာ Publish လုပ်ပြီးပါပြီ။'),
          ),
        );
        await _loadPendingBooks();
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Publish မအောင်မြင်ပါ: $e')),
      );
    }
  }
  Future<void> _returnToEditor(
    String bookId,
    String note,
  ) async {
    try {
      final result = await Supabase.instance.client.rpc(
        'super_admin_return_to_editor',
        params: {
          'p_book_id': bookId,
          'p_note': note,
        },
      );

      if (!mounted) return;

      if (result == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('စာအုပ်ကို Editor ထံ ပြန်ပို့ပြီးပါပြီ။'),
          ),
        );
        await _loadPendingBooks();
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('ပြန်ပို့ခြင်း မအောင်မြင်ပါ: $e')),
      );
    }
  }

  Future<void> _showReturnDialog(String bookId) async {
    final controller = TextEditingController();

    final note = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Return to Editor'),
          content: TextField(
            controller: controller,
            maxLines: 3,
            decoration: const InputDecoration(
              hintText: 'ပြန်ပို့ရသည့် အကြောင်းရင်းကို ရေးပါ။',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(
                dialogContext,
                controller.text.trim(),
              ),
              child: const Text('Confirm'),
            ),
          ],
        );
      },
    );

    controller.dispose();

    if (note == null) return;

    if (note.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('ပြန်ပို့ရသည့် အကြောင်းရင်းကို ရေးပေးပါ။'),
        ),
      );
      return;
    }

    await _returnToEditor(bookId, note);
  }

  Future<void> _logout() async {

  
    await Supabase.instance.client.auth.signOut();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => const LibraryHomePage(),
      ),
      (route) => false,
    );
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Super Admin Dashboard'),
        backgroundColor: const Color(0xFF174B3A),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: _loadPendingBooks,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
          ),
          IconButton(
            onPressed: _logout,
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
          ),
        ],
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : RefreshIndicator(
              onRefresh: _loadPendingBooks,
              child: _books.isEmpty
                  ? ListView(
                      children: const [
                        SizedBox(height: 100),
                        Icon(
                          Icons.library_books,
                          size: 70,
                          color: Color(0xFF174B3A),
                        ),
                        SizedBox(height: 16),
                        Center(
                          child: Text(
                            'လက်ရှိ Publish လုပ်ရန် စာအုပ်မရှိသေးပါ။',
                            style: TextStyle(fontSize: 16),
                          ),
                        ),
                      ],
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _books.length,
                      itemBuilder: (context, index) {
                        final book = _books[index];
                        final bookId = book['id'].toString();
final pdfPath = (book['pdf_url'] ?? book['storage_path'] ?? '').toString();

                        return Card(
                          margin: const EdgeInsets.only(
                            bottom: 14,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Text(
                                  book['title']?.toString() ??
                                      'Untitled',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'စာရေးသူ: ${book['author'] ?? 'မသိရှိပါ'}',
                                ),
                                Text(
                                  'အမျိုးအစား: ${book['category'] ?? 'မသတ်မှတ်ရသေးပါ'}',
                                ),
                                SizedBox(
  width: double.infinity,
  child: OutlinedButton.icon(
    onPressed: pdfPath.isEmpty
        ? null
        : () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => PdfReaderPage(
                  pdfUrl: pdfPath,
                  bookName: (book['title'] ?? 'Untitled').toString(),
                ),
              ),
            );
          },
    icon: const Icon(Icons.picture_as_pdf),
    label: const Text('View PDF'),
  ),
),
const SizedBox(height: 8),
                                const SizedBox(height: 12),
SizedBox(
  width: double.infinity,
  child: OutlinedButton.icon(
    onPressed: () => _showReturnDialog(bookId),
    icon: const Icon(Icons.reply),
    label: const Text('Return to Editor'),
  ),
),
const SizedBox(height: 8),
SizedBox(
  width: double.infinity,
  child: FilledButton.icon(
                                    onPressed: () =>
                                        _publishBook(
                                      book['id'].toString(),
                                    ),
                                    icon: const Icon(Icons.publish),
                                    label: const Text('Publish Book'),
                                    style: FilledButton.styleFrom(
                                      backgroundColor:
                                          const Color(0xFF174B3A),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
    );
  }
}

class AdminDashboardPage extends StatelessWidget {
  const AdminDashboardPage({super.key});

  Future<void> _logout(BuildContext context) async {
    await Supabase.instance.client.auth.signOut();

    if (!context.mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => const LibraryHomePage(),
      ),
      (route) => false,
    );
  }

  Future<void> _openAddBook(BuildContext context) async {
    await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => const AdminAddBookPage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('librarian Dashboard'),
        backgroundColor: const Color(0xFF174B3A),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: () => _logout(context),
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(
              Icons.admin_panel_settings,
              size: 72,
              color: Color(0xFF174B3A),
            ),
            const SizedBox(height: 16),
            const Text(
              'Welcome to Sitagu Buddhist Academy Digital Library librarian Panel',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 30),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    const Icon(
                      Icons.library_add,
                      size: 48,
                      color: Color(0xFF174B3A),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Add New Book',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'စာအုပ်အမည်၊ စာရေးသူ၊ အမျိုးအစားနှင့် PDF ဖိုင်ကို ထည့်သွင်းနိုင်ပါသည်။',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () => _openAddBook(context),
                        icon: const Icon(Icons.add),
                        label: const Text('Add New Book'),
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF174B3A),
                          padding: const EdgeInsets.all(16),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class EditorDashboardPage extends StatefulWidget {
  const EditorDashboardPage({super.key});

  @override
  State<EditorDashboardPage> createState() =>
      _EditorDashboardPageState();
}

class _EditorDashboardPageState
    extends State<EditorDashboardPage> {
  bool _loading = true;
  List<Map<String, dynamic>> _books = [];

  @override
  void initState() {
    super.initState();
    _loadPendingBooks();
  }

  Future<void> _loadPendingBooks() async {
    try {
      final data = await Supabase.instance.client
          .from('books')
          .select(
            'id, title, author, category, description, status, created_at',
          )
          .eq('status', 'pending_editor')
          .eq('is_published', false)
          .order('created_at', ascending: false);

      if (!mounted) return;

      setState(() {
        _books = List<Map<String, dynamic>>.from(data);
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => _loading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('စာအုပ်များ ရယူမရပါ: $e')),
      );
    }
  }

  Future<void> _reviewBook(
    String bookId,
    String decision,
    String note,
  ) async {
    try {
      final result = await Supabase.instance.client.rpc(
        'editor_review_book',
        params: {
          'p_book_id': bookId,
          'p_decision': decision,
          'p_note': note,
        },
      );

      if (!mounted) return;

      if (result == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              decision == 'approve'
                  ? 'Super Admin ထံ စာအုပ်ပို့ပြီးပါပြီ။'
                  : 'ပြင်ဆင်ရန် ပြန်ပို့ပြီးပါပြီ။',
            ),
          ),
        );

        await _loadPendingBooks();
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('လုပ်ဆောင်မှု မအောင်မြင်ပါ: $e')),
      );
    }
  }

  Future<void> _logout() async {
    await Supabase.instance.client.auth.signOut();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => const LibraryHomePage(),
      ),
      (route) => false,
    );
  }

  Future<void> _showReviewDialog(
    String bookId,
    String decision,
  ) async {
    final controller = TextEditingController();

    final note = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            decision == 'approve'
                ? 'Approve Book'
                : 'Request Changes',
          ),
          content: TextField(
            controller: controller,
            maxLines: 3,
            decoration: const InputDecoration(
              hintText: 'မှတ်ချက် ရေးရန် (မဖြစ်မနေမဟုတ်ပါ)',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(
                dialogContext,
                controller.text.trim(),
              ),
              child: const Text('Confirm'),
            ),
          ],
        );
      },
    );

    controller.dispose();

    if (note == null) return;

    if (decision == 'changes_requested' &&
        note.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('ပြင်ဆင်ရန် အကြောင်းရင်းကို ရေးပေးပါ။'),
        ),
      );
      return;
    }

    await _reviewBook(bookId, decision, note);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Editor Dashboard'),
        backgroundColor: const Color(0xFF174B3A),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: _loadPendingBooks,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
          ),
          IconButton(
            onPressed: _logout,
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
          ),
        ],
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : RefreshIndicator(
              onRefresh: _loadPendingBooks,
              child: _books.isEmpty
                  ? ListView(
                      children: const [
                        SizedBox(height: 100),
                        Icon(
                          Icons.library_books,
                          size: 70,
                          color: Color(0xFF174B3A),
                        ),
                        SizedBox(height: 16),
                        Center(
                          child: Text(
                            'စစ်ဆေးရန် စာအုပ်မရှိသေးပါ။',
                            style: TextStyle(fontSize: 16),
                          ),
                        ),
                      ],
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _books.length,
                      itemBuilder: (context, index) {
                        final book = _books[index];

                        final bookId =
                            book['id'].toString();
                            final pdfPath = (book['pdf_url'] ?? book['storage_path'] ?? '').toString();

                        return Card(
                          margin: const EdgeInsets.only(
                            bottom: 14,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Text(
                                  book['title']?.toString() ??
                                      'Untitled',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'စာရေးသူ: ${book['author'] ?? 'မသိရှိပါ'}',
                                ),
                                Text(
                                  'အမျိုးအစား: ${book['category'] ?? 'မသတ်မှတ်ရသေးပါ'}',
                                ),
                                if ((book['description'] ?? '')
                                    .toString()
                                    .isNotEmpty)
                                  Padding(
                                    padding:
                                        const EdgeInsets.only(
                                      top: 8,
                                    ),
                                    child: Text(
                                      'အကြောင်းအရာ: ${book['description']}',
                                    ),
                                  ),
                                if ((book['review_note'] ?? '').toString().trim().isNotEmpty)
  Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Text(
      'ပြန်လည်စစ်ဆေးရန် မှတ်ချက်: ${book['review_note']}',
      style: const TextStyle(
        color: Colors.deepOrange,
        fontWeight: FontWeight.bold,
      ),
    ),
  ),
const SizedBox(height: 16),
SizedBox(
  width: double.infinity,
  child: OutlinedButton.icon(
    onPressed: pdfPath.isEmpty
        ? null
        : () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => PdfReaderPage(
                  pdfUrl: pdfPath,
                  bookName: (book['title'] ?? 'Untitled').toString(),
                ),
              ),
            );
          },
    icon: const Icon(Icons.picture_as_pdf),
    label: const Text('View PDF'),
  ),
),
const SizedBox(height: 12),
Row(
  children: [
                                    Expanded(
                                      child: FilledButton(
                                        onPressed: () =>
                                            _showReviewDialog(
                                          bookId,
                                          'approve',
                                        ),
                                        style:
                                            FilledButton.styleFrom(
                                          backgroundColor:
                                              const Color(
                                            0xFF174B3A,
                                          ),
                                        ),
                                        child: const Text(
                                          'Approve',
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: OutlinedButton(
                                        onPressed: () =>
                                            _showReviewDialog(
                                          bookId,
                                          'changes_requested',
                                        ),
                                        child: const Text(
                                          'Request Changes',
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
    );
  }
}
