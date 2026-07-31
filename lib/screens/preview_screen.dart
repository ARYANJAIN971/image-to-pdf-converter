import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:open_filex/open_filex.dart';

import 'package:share_plus/share_plus.dart';
import 'package:cross_file/cross_file.dart';

class PreviewScreen extends StatefulWidget {
  final List<XFile> images;

const PreviewScreen({
  super.key,
  required this.images,
});

@override
State<PreviewScreen> createState() => _PreviewScreenState();
}

class _PreviewScreenState extends State<PreviewScreen> {

late List<XFile> images;
final TextEditingController _fileNameController =
    TextEditingController(text: "MyPDF");
final ImagePicker _picker = ImagePicker();  
bool _isGenerating = false;
File? _generatedPdf;
@override
void initState() {
  super.initState();
  images = List.from(widget.images);
}
Future<void> _addMoreImages() async {
  final List<XFile> newImages = await _picker.pickMultiImage();

  if (newImages.isNotEmpty) {
    setState(() {
      images.addAll(newImages);
    });
  }
}
Future<void> _createPdf() async {
  if (images.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Please select images first")),
    );
    return;
  }

  setState(() {
    _isGenerating = true;
  });

  final pdf = pw.Document();

  for (final image in images) {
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

  setState(() {
    _isGenerating = false;
  });

  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text("✅ PDF Created Successfully!"),
    ),
  );

  await OpenFilex.open(file.path);
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
  appBar: AppBar(
    title: Text("${images.length} Images"),
    centerTitle: true,
    elevation: 0,
    backgroundColor: Colors.white,
    foregroundColor: Colors.black,
    actions: [
      IconButton(
        tooltip: "Share PDF",
        onPressed: _generatedPdf == null
            ? null
            : () async {
                await SharePlus.instance.share(
                  ShareParams(
                    files: [
                      XFile(_generatedPdf!.path),
                    ],
                    text: "PDF created using Image to PDF Converter",
                  ),
                );
              },
        icon: const Icon(Icons.share_rounded),
      ),
    ],
  ),
     
     body: SafeArea(
  child: Padding(
  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
  child: Column(
    children: [

      Center(
  child: SizedBox(
  width: 240,
  height: 54,
  child: OutlinedButton.icon(
    onPressed: _addMoreImages,
    icon: const Icon(
  Icons.add,
  color: Colors.white,
  size: 22,
),
    label: const Text(
      "Add More Images",
      style: TextStyle(
  fontSize: 16,
  fontWeight: FontWeight.w600,
  color: Colors.white,
),
    ),
    style: OutlinedButton.styleFrom(
  side: BorderSide.none,
  backgroundColor: const Color(0xFFE53935),
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(18),
  ),
),
    ),
  ),
),
  
      const SizedBox(height: 20),

      
if (images.isNotEmpty)
TextField(
  controller: _fileNameController,
  decoration: InputDecoration(
    labelText: "PDF Name",
    hintText: "Example: Resume",
    prefixIcon: const Icon(
      Icons.picture_as_pdf_rounded,
      color: Color(0xFFE53935),
    ),
    filled: true,
    fillColor: Colors.white,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide.none,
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
        color: Color(0xFFE53935),
        width: 2,
      ),
    ),
  ),
),

const SizedBox(height: 16),




      Expanded(
  child: images.isEmpty
      ? Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
  width: 130,
  height: 130,
  decoration: BoxDecoration(
    color: const Color(0xFFFFEBEE),
    borderRadius: BorderRadius.circular(30),
  ),
  child: const Icon(
    Icons.photo_library_outlined,
    size: 70,
    color: Color(0xFFE53935),
  ),
),

              SizedBox(height: 24),

              Text(
                "No images added yet",
                style: const TextStyle(
  fontSize: 24,
  fontWeight: FontWeight.bold,
  color: Color(0xFF222222),
),
              ),

              SizedBox(height: 10),

              Text(
                "Add images to start creating your PDF",
                textAlign: TextAlign.center,
                style: const TextStyle(
  fontSize: 15,
  color: Colors.grey,
  height: 1.5,
),
              ),
            ],
          ),
        )
      : GridView.builder(
          itemCount: images.length,

          gridDelegate:
              const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),

          itemBuilder: (context, index) {
  return Stack(
    children: [

      Card(
        elevation: 8,
        shadowColor: Colors.black.withOpacity(0.12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Image.file(
            File(images[index].path),
            width: double.infinity,
            height: double.infinity,
            fit: BoxFit.cover,
          ),
        ),
      ),

      Positioned(
        top: 10,
        right: 10,
        child: Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.90),
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: IconButton(
            padding: EdgeInsets.zero,
            splashRadius: 18,
            icon: const Icon(
              Icons.delete_outline_rounded,
              color: Color(0xFF666666),
              size: 18,
            ),
            onPressed: () {
              setState(() {
                images.removeAt(index);
              });
            },
          ),
        ),
      ),

      Positioned(
        left: 10,
        bottom: 10,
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
  );
},
        ),
           ),

      if (images.isNotEmpty) ...[
  const SizedBox(height: 16),

  Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: [
    SizedBox(
  height: 56,
  child: ElevatedButton.icon(
    onPressed: _isGenerating ? null : _createPdf,
    icon: const Icon(Icons.picture_as_pdf_rounded),
    label: const Text("Convert to PDF"),
    style: ElevatedButton.styleFrom(
      backgroundColor: const Color(0xFFE53935),
      foregroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
    ),
  ),
),

const SizedBox(height: 16),
         SizedBox(
  height: 56,
  child: OutlinedButton.icon(
              onPressed: () {
  setState(() {
    images.clear();
  });
},
              icon: const Icon(Icons.delete_outline_rounded),
              label: const Text("Delete All"),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                minimumSize: const Size.fromHeight(56),
                side: const BorderSide(color: Colors.red),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),

          

          
        ],
           ),
],

       ],
  ),
),
),
    );
  }
}