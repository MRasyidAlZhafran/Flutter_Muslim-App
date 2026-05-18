import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfilePhotoView extends StatelessWidget {
  final String avatarUrl;
  final String name;

  const ProfilePhotoView({
    super.key,
    required this.avatarUrl,
    required this.name,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Container untuk gambar dengan lebar full
          Center(
            child: Container(
              width: double.infinity, // Lebar penuh ke kiri dan kanan
              margin: const EdgeInsets.symmetric(horizontal: 0), // Tanpa margin
              child: AspectRatio(
                aspectRatio: 1 / 1, // Membuat kotak sempurna (persegi)
                child: avatarUrl.isNotEmpty
                    ? Image.network(
                        avatarUrl,
                        fit: BoxFit.cover, // Gambar memenuhi kotak
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: Colors.grey.shade300,
                            child: Center(
                              child: Text(
                                name.isNotEmpty ? name[0].toUpperCase() : "?",
                                style: const TextStyle(
                                  fontSize: 64,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          );
                        },
                      )
                    : Container(
                        color: Colors.grey.shade300,
                        child: Center(
                          child: Text(
                            name.isNotEmpty ? name[0].toUpperCase() : "?",
                            style: const TextStyle(
                              fontSize: 64,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
              ),
            ),
          ),

          // Tombol back di kiri atas
          Positioned(
            top: 40,
            left: 20,
            child: IconButton(
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.arrow_back,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              onPressed: () => Navigator.pop(context),
            ),
          ),

          // Tombol edit di kanan atas
          Positioned(
            top: 40,
            right: 20,
            child: IconButton(
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.edit, color: Colors.white, size: 24),
              ),
              onPressed: () async {
                try {
                  final image = await ImagePicker().pickImage(
                    source: ImageSource.gallery,
                    maxWidth: 1024,
                    maxHeight: 1024,
                    imageQuality: 85,
                  );

                  if (image != null) {
                    // Tampilkan loading
                    if (context.mounted) {
                      showDialog(
                        context: context,
                        barrierDismissible: false,
                        builder: (BuildContext context) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        },
                      );
                    }

                    final bytes = await image.readAsBytes();
                    final fileName =
                        '${DateTime.now().millisecondsSinceEpoch}.jpg';

                    await Supabase.instance.client.storage
                        .from('avatars')
                        .uploadBinary(fileName, bytes);

                    final publicUrl = Supabase.instance.client.storage
                        .from('avatars')
                        .getPublicUrl(fileName);

                    await Supabase.instance.client.auth.updateUser(
                      UserAttributes(data: {'avatar_url': publicUrl}),
                    );

                    // refresh session supaya metadata terbaru masuk
                    await Supabase.instance.client.auth.refreshSession();

                    if (context.mounted) {
                      Navigator.pop(context); // tutup dialog loading
                      Navigator.pop(context); // kembali ke halaman profil

                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Foto profil berhasil diganti"),
                          backgroundColor: Colors.green,
                        ),
                      );
                    }
                  }
                } catch (e) {
                  if (context.mounted) {
                    Navigator.pop(context); // tutup dialog loading jika ada

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text("Gagal: ${e.toString()}"),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
