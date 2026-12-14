import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final supabase = Supabase.instance.client;
  final nameController = TextEditingController();
  final emailController = TextEditingController();

  bool loading = true;
  bool saving = false;
  bool editing = false;
  String oldName = '';

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  // READ Profile
  Future<void> loadProfile() async {
    try {
      final user = supabase.auth.currentUser;
      if (user == null) throw Exception('Please login first');

      final data = await supabase
          .from('profiles')
          .select()
          .eq('id', user.id)
          .maybeSingle();

      nameController.text =
          data?['full_name']?.toString() ??
          user.userMetadata?['full_name']?.toString() ??
          '';

      oldName = nameController.text;
      emailController.text = user.email ?? '';
    } catch (e) {
      showMessage('Error: $e');
    }

    if (mounted) setState(() => loading = false);
  }

  // UPDATE Profile
  Future<void> updateProfile() async {
    final user = supabase.auth.currentUser;
    final name = nameController.text.trim();

    if (user == null) return;
    if (name.isEmpty) {
      showMessage('Please enter your name.');
      return;
    }

    setState(() => saving = true);

    try {
      await supabase.from('profiles').upsert({
        'id': user.id,
        'email': user.email,
        'full_name': name,
      });

      await supabase.auth.updateUser(UserAttributes(data: {'full_name': name}));

      oldName = name;

      if (!mounted) return;
      setState(() {
        saving = false;
        editing = false;
      });

      showMessage('Profile updated successfully!');
    } catch (e) {
      if (!mounted) return;
      setState(() => saving = false);
      showMessage('Update failed: $e');
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Profile'), centerTitle: true),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(25),
              child: Column(
                children: [
                  const CircleAvatar(
                    radius: 50,
                    backgroundColor: Color(0xFFE8DDF3),
                    child: Icon(
                      Icons.person,
                      size: 55,
                      color: Colors.deepPurple,
                    ),
                  ),
                  const SizedBox(height: 25),

                  TextField(
                    controller: nameController,
                    readOnly: !editing,
                    decoration: const InputDecoration(
                      labelText: 'Full Name',
                      prefixIcon: Icon(Icons.person_outline),
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 18),

                  TextField(
                    controller: emailController,
                    readOnly: true,
                    decoration: const InputDecoration(
                      labelText: 'Email Address',
                      prefixIcon: Icon(Icons.email_outlined),
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 25),

                  if (!editing)
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          setState(() => editing = true);
                        },
                        icon: const Icon(Icons.edit),
                        label: const Text('Edit Profile'),
                      ),
                    )
                  else
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: saving
                                ? null
                                : () {
                                    nameController.text = oldName;
                                    setState(() => editing = false);
                                  },
                            child: const Text('Cancel'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: saving ? null : updateProfile,
                            icon: const Icon(Icons.save),
                            label: Text(saving ? 'Saving...' : 'Save Changes'),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
    );
  }
}
