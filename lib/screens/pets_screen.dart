
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:pet_app_flutter/screens/add_pet_screen.dart';
import '../models/pet.dart';
import '../services/api_service.dart';
import '../utils/session_manager.dart';
import 'login_screen.dart';

class PetsScreen extends StatefulWidget {
  const PetsScreen({super.key});

  @override
  State<PetsScreen> createState() => _PetsScreenState();
}

class _PetsScreenState extends State<PetsScreen> {
  List<Pet> pets = [];
  bool loading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { loading = true; error = null; });
    try {
      final list = await ApiService.fetchPets();
      setState(() { pets = list; });
    } catch (e) {
      setState(() { error = e.toString(); });
    } finally {
      setState(() { loading = false; });
    }
  }

  void _showPetDialog({Pet? pet}) {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: pet?.name ?? "");
    final speciesCtrl = TextEditingController(text: pet?.species ?? "");
    final breedCtrl = TextEditingController(text: pet?.breed ?? "");
    final birthDateCtrl = TextEditingController(text: pet?.birthDate ?? "");
    final avatarCtrl = TextEditingController(text: pet?.avatarUrl ?? "");

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(pet == null ? "新增寵物" : "編輯寵物"),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: "名字"),
                  validator: (v) => v == null || v.trim().isEmpty ? "請輸入名字" : null,
                ),
                TextFormField(
                  controller: speciesCtrl,
                  decoration: const InputDecoration(labelText: "物種"),
                ),
                TextFormField(
                  controller: breedCtrl,
                  decoration: const InputDecoration(labelText: "品種"),
                ),
                TextFormField(
                  controller: avatarCtrl,
                  decoration: const InputDecoration(labelText: "頭像 URL"),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("取消")),
          FilledButton(
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              try {
                if (pet == null) {
                  await ApiService.createPet(
                    name: nameCtrl.text.trim(),
                    species: speciesCtrl.text.trim(),
                    breed: breedCtrl.text.trim(),
                    birthDate: birthDateCtrl.text.trim(),
                    avatarUrl: avatarCtrl.text.trim(),
                  );
                } else {
                  await ApiService.updatePet(
                    id: pet.id,
                    name: nameCtrl.text.trim(),
                    species: speciesCtrl.text.trim(),
                    birthDate: birthDateCtrl.text.trim(),
                    breed: breedCtrl.text.trim(),
                    avatarUrl: avatarCtrl.text.trim(),
                  );
                }
                if (mounted) Navigator.pop(ctx);
                _load();
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("儲存失敗: $e")));
                }
              }
            },
            child: Text(pet == null ? "新增" : "更新"),
          ),
        ],
      ),
    );
  }

  Future<void> _logout() async {
    await SessionManager.clearToken();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("我的寵物"),
        actions: [
          IconButton(onPressed: _load, icon: const Icon(Icons.refresh)),
          IconButton(onPressed: _logout, icon: const Icon(Icons.logout)),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // 導到新增寵物頁面
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => AddPetScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          SizedBox(
            height: 160,
            child: Lottie.asset('assets/animations/pet.json', repeat: true),
          ),
          Expanded(
            child: loading
                ? const Center(child: CircularProgressIndicator())
                : error != null
                    ? Center(child: Text(error!))
                    : pets.isEmpty
                        ? const Center(child: Text("目前沒有寵物"))
                        : ListView.builder(
                            padding: const EdgeInsets.all(12),
                            itemCount: pets.length,
                            itemBuilder: (ctx, i) {
                              final pet = pets[i];
                              return Card(
                                elevation: 3,
                                margin: const EdgeInsets.symmetric(vertical: 8),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                child: ListTile(
                                  leading: FutureBuilder<String?>(
                                    future: pet.avatarUrl.isNotEmpty
                                        ? Future.value(pet.avatarUrl)
                                        : ApiService.fetchPexelsImage(pet.breed),
                                    builder: (context, snapshot) {
                                      if (snapshot.connectionState != ConnectionState.done) {
                                        return CircleAvatar(
                                          radius: 24,
                                          child: const CircularProgressIndicator(strokeWidth: 2),
                                        );
                                      }
                                      final imageUrl = snapshot.data;
                                      if (imageUrl == null) {
                                        return const CircleAvatar(
                                          radius: 24,
                                          child: Icon(Icons.pets),
                                        );
                                      }
                                      return CircleAvatar(
                                        radius: 24,
                                        backgroundImage: NetworkImage(imageUrl),
                                      );
                                    },
                                  ),
                                  title: Text(pet.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                                  subtitle: Text("${pet.species} - ${pet.breed}"),
                                  onTap: () => _showPetDialog(pet: pet),
                                  trailing: IconButton(
                                    icon: const Icon(Icons.delete, color: Colors.red),
                                    onPressed: () async {
                                      final confirmed = await showDialog<bool>(
                                        context: context,
                                        builder: (ctx) => AlertDialog(
                                          title: const Text("刪除確認"),
                                          content: Text("確定要刪除「${pet.name}」嗎？"),
                                          actions: [
                                            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text("取消")),
                                            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text("刪除")),
                                          ],
                                        ),
                                      );
                                      if (confirmed == true) {
                                        try {
                                          await ApiService.deletePet(pet.id);
                                          _load();
                                        } catch (e) {
                                          if (mounted) {
                                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("刪除失敗: $e")));
                                          }
                                        }
                                      }
                                    },
                                  ),
                                ),
                              );
                            },
                          ),
          ),
        ],
      ),
    );
  }
}
