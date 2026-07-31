import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

import 'package:image_picker/image_picker.dart';
import 'preview_screen.dart';














class HomePageScreen extends StatefulWidget {
  const HomePageScreen({super.key});

  @override
  State<HomePageScreen> createState() => _HomePageScreenState();
}

class _HomePageScreenState extends State<HomePageScreen> {
  


final ImagePicker _picker = ImagePicker();

Future<void> _pickImages() async {
  final images = await _picker.pickMultiImage();

  if (!mounted) return;

  if (images.isNotEmpty) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PreviewScreen(images: images),
      ),
    );
  }
}
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFBFB),

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 20,
          ),
          child: Column(
            children: [
              const Spacer(),

              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: const Icon(
                  Icons.picture_as_pdf_rounded,
                  size: 65,
                  color: AppColors.primary,
                ),
              ),

              const SizedBox(height: 30),

              const Text(
                "Image to PDF",
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 10),

              Text(
                "Convert your photos into\nprofessional PDF documents",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 17,
                  color: Colors.grey.shade600,
                  height: 1.5,
                ),
              ),

              const SizedBox(height: 35),

              _feature(Icons.speed, "Fast Conversion"),
              const SizedBox(height: 15),

              _feature(Icons.verified_user, "Secure & Offline"),
              const SizedBox(height: 15),

              _feature(Icons.high_quality, "High Quality PDF"),

              const Spacer(),

              SizedBox(
                width: double.infinity,
                height: 58,
                child: ElevatedButton.icon(
                  onPressed: _pickImages,
                  icon: const Icon(Icons.photo_library),
                  label: const Text(
                    "Select Images",
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 25),
            ],
          ),
        ),
      ),
    );
  }

  Widget _feature(IconData icon, String text) {
    return Row(
      children: [
        Icon(
          icon,
          color: AppColors.primary,
        ),
        const SizedBox(width: 15),
        Text(
          text,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}