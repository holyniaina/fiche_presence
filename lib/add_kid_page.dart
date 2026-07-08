import 'package:flutter/foundation.dart';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'database_helper.dart';

class AddKidPage extends StatefulWidget {
  const AddKidPage({super.key});

  @override
  State<AddKidPage> createState() => _AddKidPageState();
}

class _AddKidPageState extends State<AddKidPage> {
  final nameController = TextEditingController();
  final ageController = TextEditingController();

  String? photoPath;

  Future<void> pickImage() async {
    final picker = ImagePicker();

    final image = await picker.pickImage(
      source: ImageSource.gallery,
    );

    if (image != null) {
      setState(() {
        photoPath = image.path;
      });
    }
  }

  Future<void> saveKid() async {
    print("here");

    final db = await DatabaseHelper.instance.database;

    final result = await db.insert(
      'kids',
      {
        'name': nameController.text.trim(),
        'age': int.tryParse(ageController.text.trim()) ?? 0,
        'photo': photoPath ?? '',
      },
    );

    print("Inserted ID: $result");

    final data = await db.query('kids');
    print("ALL KIDS:");
    for (final row in data) {
      print(row);
    }

    if (!mounted) return;

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add Kid")),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: "Name"),
            ),
            TextField(
              controller: ageController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Age"),
            ),

            const SizedBox(height: 20),

            // 🖼 Image preview
            photoPath != null
                ? Image.file(
                    File(photoPath!),
                    height: 100,
                  )
                : const Text("No image selected"),

            const SizedBox(height: 10),

            ElevatedButton(
              onPressed: pickImage,
              child: const Text("Pick Image"),
            ),

            const SizedBox(height: 10),

            ElevatedButton(
              onPressed: saveKid,
              child: const Text("Save Kid"),
            ),
          ],
        ),
      ),
    );
  }
}