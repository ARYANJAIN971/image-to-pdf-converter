import 'dart:io';
import 'dart:typed_data';
import 'package:pdf/pdf.dart';

import 'package:path_provider/path_provider.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:open_filex/open_filex.dart';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';


import 'package:share_plus/share_plus.dart';

import 'theme/app_theme.dart';
import 'widgets/custom_button.dart';
import 'theme/app_colors.dart';
import 'screens/home_page.dart';



void main() {
  runApp(const ImageToPdfApp());
}

class ImageToPdfApp extends StatefulWidget {
  const ImageToPdfApp({super.key});

  @override
  State<ImageToPdfApp> createState() => _ImageToPdfAppState();
}

class _ImageToPdfAppState extends State<ImageToPdfApp> {
 

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Image to PDF Converter',

      theme: AppTheme.lightTheme,

home: const HomePageScreen(),
    );
  }
}
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ImagePicker _picker = ImagePicker();
final List<XFile> _images = [];
  final TextEditingController _fileNameController =
    TextEditingController(text: "MyPDF");
    bool _isGenerating = false;
    
    File? _generatedPdf;
    

  Future<void> _pickImages() async {
    final List<XFile> selectedImages = await _picker.pickMultiImage();

    if (selectedImages.isNotEmpty) {
     setState(() {
  _images.clear();
  _images.addAll(selectedImages);
});
    } 
}
void _clearImages() {
  setState(() {
    _images.clear();
  });
}

  Future<void> _createPdf() async {
  if (_images.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Please select images first")),
    );
    return;
  }
  setState(() {
  _isGenerating = true;
});
  

  final pdf = pw.Document();

  for (final image in _images) {
    final Uint8List imageBytes = await File(image.path).readAsBytes();

    final pdfImage = pw.MemoryImage(imageBytes);

    pdf.addPage(
  pw.Page(
    pageFormat: PdfPageFormat.a4,
    build: (context) {
      return pw.Center(
        child: pw.Image(
          pdfImage,
          fit: pw.BoxFit.contain,
        ),
      );
    },
  ),
);
  }

  final directory = await getApplicationDocumentsDirectory();

  final file = File(
  "${directory.path}/${_fileNameController.text.trim()}.pdf",
);

  await file.writeAsBytes(await pdf.save());
  _generatedPdf = file;

  ScaffoldMessenger.of(context).showSnackBar(
   SnackBar(
  content: const Text("✅ PDF Created Successfully!"),
)
  );
setState(() {
  _isGenerating = false;
});
  await OpenFilex.open(file.path);
}

Future<void> _sharePdf() async {
  if (_generatedPdf == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Generate a PDF first"),
      ),
    );
    return;
  }

  await SharePlus.instance.share(
    ShareParams(
      files: [XFile(_generatedPdf!.path)],
      text: 'PDF created with Image to PDF Converter',
    ),
  );
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
  appBar: AppBar(
  toolbarHeight: 70,
  centerTitle: true,
  title: Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.primary.withOpacity(0.10),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(
          Icons.picture_as_pdf_rounded,
          color: AppColors.primary,
          size: 28,
        ),
      ),

      const SizedBox(width: 12),

      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            "Image to PDF",
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),

          Text(
            "Fast • Simple • Professional",
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
         ],
    ),

    actions: [],
    
    
  ),
      body: SafeArea(
  child: ListView(
    padding: const EdgeInsets.all(16),
    
          children: [
            Card(
  elevation: 8,
  shadowColor: AppColors.primary.withOpacity(0.15),
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(22),
  ),
  child: Padding(
   padding: const EdgeInsets.symmetric(
  horizontal: 24,
  vertical: 12,
),
    child: Column(
      children: [
        Icon(
  Icons.picture_as_pdf_rounded,
  size: 46,
  color: AppColors.primary,
),
        const SizedBox(height: 18),

        const Text(
          "Convert Images to PDF",
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),

       

        const SizedBox(height: 10),

        Text(
          "Select multiple images, arrange them in any order and generate a high-quality PDF in seconds.",
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 15,
            color: Colors.grey.shade700,
            height: 1.5,
          ),
        ),
      ],
    ),
  ),
),

const SizedBox(height: 24),
            SizedBox(
  width: double.infinity,
  height: 55,
 child: ElevatedButton.icon(
  style: ElevatedButton.styleFrom(
    backgroundColor: AppColors.primary,
    foregroundColor: Colors.white,
    elevation: 3,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
    ),
  ),
  onPressed: _pickImages,
  icon: const Icon(Icons.photo_library),
  label: const Text(
    "Select Images",
    style: TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.w600,
    ),
  ),
),
),

const SizedBox(height: 15),

SizedBox(
  width: double.infinity,
  height: 55,
  child: ElevatedButton.icon(
  style: ElevatedButton.styleFrom(
    backgroundColor: AppColors.primaryDark,
    foregroundColor: Colors.white,
    elevation: 4,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
    ),
  ),
  onPressed: _isGenerating ? null : _createPdf,
  icon: const Icon(Icons.picture_as_pdf_rounded),
  label: _isGenerating
      ? const SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(
            strokeWidth: 3,
            color: Colors.white,
          ),
        )
      : const Text(
          "Convert to PDF",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
),
),

const SizedBox(height: 12),

SizedBox(
  width: double.infinity,
  height: 55,
  child: ElevatedButton.icon(
  style: ElevatedButton.styleFrom(
    backgroundColor: const Color(0xFF424242),
    foregroundColor: Colors.white,
    elevation: 3,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
    ),
  ),
  onPressed: _generatedPdf == null ? null : _sharePdf,
  icon: const Icon(Icons.share_rounded),
  label: const Text(
    "Share PDF",
    style: TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.w600,
    ),
  ),
),
),
const SizedBox(height: 12),

SizedBox(
  width: double.infinity,
  height: 55,
  child: ElevatedButton.icon(
    style: ElevatedButton.styleFrom(
      backgroundColor: Colors.red,
      foregroundColor: Colors.white,
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
    ),
    onPressed: _images.isEmpty ? null : _clearImages,
    icon: const Icon(Icons.delete_forever),
    label: const Text(
      "Delete All",
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
      ),
    ),
  ),
),


const SizedBox(height: 20),

TextField(
  controller: _fileNameController,
  style: const TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w500,
  ),
  decoration: InputDecoration(
    labelText: "Save PDF As",
    hintText: "Example: Notes, Assignment, Resume",

    filled: true,
    fillColor: Colors.white,

    prefixIcon: const Icon(
      Icons.picture_as_pdf_rounded,
      color: AppColors.primary,
    ),

    contentPadding: const EdgeInsets.symmetric(
      horizontal: 18,
      vertical: 18,
    ),

    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(
        color: Colors.grey.shade300,
      ),
    ),

    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(
        color: AppColors.primary,
        width: 2,
      ),
    ),
  ),
),
const SizedBox(height: 10),



SizedBox(
  height: _images.isEmpty ? 350 : (_images.length <= 2 ? 180 : 350),
              child: _images.isEmpty
    ? Center(
  child: Column(
    mainAxisAlignment: MainAxisAlignment.center,
          
          children: [
            Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.photo_library_outlined,
                size: 55,
                color: AppColors.primary,
              ),
            ),

            const SizedBox(height: 24),

            const Text(
              "No Images Selected",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            Text(
              "Tap 'Select Images' above\nto begin creating your PDF",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
          ],
        ),
      )
                   : GridView.builder(
  shrinkWrap: true,
  physics: const NeverScrollableScrollPhysics(),
  padding: const EdgeInsets.all(5),
  itemCount: _images.length,
  

  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
  crossAxisCount: 3,
  crossAxisSpacing: 8,
  mainAxisSpacing: 8,
  childAspectRatio: 0.75,
),

  

  itemBuilder: (context, index) {
    return AnimatedContainer(
  duration: const Duration(milliseconds: 250),
      key: ValueKey(_images[index].path),

      child: Stack(
        children: [ 
          Card(
  elevation: 8,
  shadowColor: Colors.black.withOpacity(0.12),
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(18),
  ),
  child: Container(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(18),
      border: Border.all(
        color: AppColors.primary.withOpacity(0.12),
        width: 1,
      ),
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Image.file(
        File(_images[index].path),
        width: double.infinity,
        height: double.infinity,
        fit: BoxFit.cover,
      ),
    ),
  ),
),
      

Positioned(
  top: 8,
  right: 8,
  child: Material(
    color: Colors.white,
    elevation: 4,
    shape: const CircleBorder(),
    child: InkWell(
      customBorder: const CircleBorder(),
      onTap: () {
        setState(() {
          _images.removeAt(index);
        });
      },
      child: const Padding(
        padding: EdgeInsets.all(7),
        child: Icon(
          Icons.close_rounded,
          color: Colors.redAccent,
          size: 18,
        ),
      ),
    ),
  ),
),

          Positioned(
            left: 8,
            bottom: 8,
            child: CircleAvatar(
              radius: 14,
              backgroundColor: Colors.black54,
              child: Text(
                "${index + 1}",
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                ),
              ),
            ),
          ),
        ],
      ),
    );
    },
),
),
             ],
        ),
      ),
      floatingActionButton: _images.isEmpty
          ? null
          : FloatingActionButton.extended(
              onPressed: _pickImages,
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add_photo_alternate_rounded),
              label: const Text("Add Images"),
            ),
    );
  }
}