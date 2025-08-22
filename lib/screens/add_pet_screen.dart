import 'package:flutter/material.dart';
import '../models/NewPet.dart';
import '../services/api_service.dart';

class AddPetScreen extends StatefulWidget {
  @override
  State<AddPetScreen> createState() => _AddPetScreenState();
}

class _AddPetScreenState extends State<AddPetScreen> {
  final _formKey = GlobalKey<FormState>();
  final nameCtrl = TextEditingController();
  final speciesCtrl = TextEditingController();
  final breedCtrl = TextEditingController();
  final birthDateCtrl = TextEditingController();
  String gender = 'Unknown';
  final avatarUrlCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('新增寵物')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: '名字'),
                validator: (v) => v!.isEmpty ? '請輸入名字' : null,
              ),
              TextFormField(
                controller: speciesCtrl,
                decoration: const InputDecoration(labelText: '物種'),
              ),
              TextFormField(
                controller: breedCtrl,
                decoration: const InputDecoration(labelText: '品種'),
              ),
              TextFormField(
                controller: birthDateCtrl,
                decoration: const InputDecoration(labelText: '出生日期 (YYYY-MM-DD)'),
              ),
              DropdownButtonFormField<String>(
                value: gender,
                items: const [
                  DropdownMenuItem(value: 'Male', child: Text('公')),
                  DropdownMenuItem(value: 'Female', child: Text('母')),
                  DropdownMenuItem(value: 'Unknown', child: Text('未知')),
                ],
                onChanged: (v) => setState(() => gender = v!),
                decoration: const InputDecoration(labelText: '性別'),
              ),
              TextFormField(
                controller: avatarUrlCtrl,
                decoration: const InputDecoration(labelText: '大頭貼 URL'),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () async {
                  if (_formKey.currentState!.validate()) {
                    try {
                      await ApiService.addPet(NewPet(
                        name: nameCtrl.text,
                        species: speciesCtrl.text,
                        breed: breedCtrl.text,
                        birthDate: birthDateCtrl.text,
                        gender: gender,
                        avatarUrl: avatarUrlCtrl.text,
                      ));
                      Navigator.pop(context); // 新增成功返回列表
                    } catch (e) {
                      ScaffoldMessenger.of(context)
                          .showSnackBar(SnackBar(content: Text(e.toString())));
                    }
                  }
                },
                child: const Text('新增寵物'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
