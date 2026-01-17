import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'dart:convert';
import 'dart:io';

void main() {
  runApp(const MiApp());
}

class MiApp extends StatelessWidget {
  const MiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Notas de Amor',
      theme: ThemeData(
        primarySwatch: Colors.pink,
        useMaterial3: true,
      ),
      home: const PantallaNotas(),
    );
  }
}

class PantallaNotas extends StatefulWidget {
  const PantallaNotas({super.key});

  @override
  State<PantallaNotas> createState() => _PantallaNotasState();
}

class _PantallaNotasState extends State<PantallaNotas> {
  // ⚠️ CAMBIA ESTA IP por la IP de tu computadora donde corre el backend
  final String apiUrl = 'https://back-fastapi-60rd.onrender.com';

  List<dynamic> notas = [];
  bool cargando = false;
  final ImagePicker _picker = ImagePicker();

  // Colores disponibles para las notas
  final List<Map<String, dynamic>> coloresDisponibles = [
    {'nombre': 'Rosa', 'color': const Color(0xFFFFEBEE), 'hex': '#FFEBEE'},
    {'nombre': 'Morado', 'color': const Color(0xFFF3E5F5), 'hex': '#F3E5F5'},
    {'nombre': 'Azul', 'color': const Color(0xFFE3F2FD), 'hex': '#E3F2FD'},
    {'nombre': 'Verde', 'color': const Color(0xFFE8F5E9), 'hex': '#E8F5E9'},
    {'nombre': 'Amarillo', 'color': const Color(0xFFFFF9C4), 'hex': '#FFF9C4'},
    {'nombre': 'Naranja', 'color': const Color(0xFFFFE0B2), 'hex': '#FFE0B2'},
    {'nombre': 'Rojo', 'color': const Color(0xFFFFCDD2), 'hex': '#FFCDD2'},
    {'nombre': 'Gris', 'color': const Color(0xFFF5F5F5), 'hex': '#F5F5F5'},
  ];

  String obtenerSaludo() {
    final hora = DateTime.now().hour;
    if (hora >= 6 && hora < 12) {
      return '☀️ Buenos días, amor';
    } else if (hora >= 12 && hora < 20) {
      return '🌤️ Buenas tardes, amor';
    } else {
      return '🌙 Buenas noches, amor';
    }
  }

  @override
  void initState() {
    super.initState();
    cargarNotas();
  }

  Future<void> cargarNotas() async {
    setState(() => cargando = true);

    print('🔵 [GET] Cargando notas desde: $apiUrl/notas');

    try {
      final response = await http.get(Uri.parse('$apiUrl/notas'));

      print('📥 [GET] Status Code: ${response.statusCode}');
      print('📥 [GET] Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          notas = data['notas'];
          cargando = false;
        });
        print('✅ [GET] Notas cargadas exitosamente: ${notas.length} notas');
      } else {
        print('❌ [GET] Error: Status ${response.statusCode}');
      }
    } catch (e) {
      setState(() => cargando = false);
      print('❌ [GET] Exception: $e');
      mostrarError('Error al cargar notas: $e');
    }
  }

  Future<void> enviarNota(String mensaje, {File? imagen, String color = '#FFEBEE'}) async {
    print('🔵 [POST] Enviando nota a: $apiUrl/notas');
    print('📤 [POST] Mensaje: $mensaje');
    print('📤 [POST] Tiene imagen: ${imagen != null}');
    print('📤 [POST] Color: $color');

    try {
      String? imagenBase64;
      if (imagen != null) {
        final bytes = await imagen.readAsBytes();
        imagenBase64 = base64Encode(bytes);
        print('📤 [POST] Tamaño imagen (bytes): ${bytes.length}');
      }

      final body = {
        'mensaje': mensaje,
        'imagen_base64': imagenBase64,
        'color': color,
      };

      print('📤 [POST] Body (sin imagen): ${json.encode({
        'mensaje': mensaje,
        'imagen_base64': imagenBase64 != null ? '[BASE64_DATA]' : null,
        'color': color,
      })}');

      final response = await http.post(
        Uri.parse('$apiUrl/notas'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(body),
      );

      print('📥 [POST] Status Code: ${response.statusCode}');
      print('📥 [POST] Response Body: ${response.body}');

      if (response.statusCode == 200) {
        print('✅ [POST] Nota enviada exitosamente');
        cargarNotas();
      } else {
        print('❌ [POST] Error: Status ${response.statusCode}');
      }
    } catch (e) {
      print('❌ [POST] Exception: $e');
      mostrarError('Error al enviar nota: $e');
    }
  }

  Future<void> eliminarNota(int id) async {
    print('🔵 [DELETE] Eliminando nota ID: $id');
    print('🗑️ [DELETE] URL: $apiUrl/notas/$id');

    try {
      final response = await http.delete(Uri.parse('$apiUrl/notas/$id'));

      print('📥 [DELETE] Status Code: ${response.statusCode}');
      print('📥 [DELETE] Response Body: ${response.body}');

      if (response.statusCode == 200) {
        print('✅ [DELETE] Nota eliminada exitosamente');
      } else {
        print('❌ [DELETE] Error: Status ${response.statusCode}');
      }

      cargarNotas();
    } catch (e) {
      print('❌ [DELETE] Exception: $e');
      mostrarError('Error al eliminar nota: $e');
    }
  }

  void mostrarError(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensaje)),
    );
  }

  void mostrarDialogoNuevaNota() {
    final controller = TextEditingController();
    File? imagenSeleccionada;
    String colorSeleccionado = '#FFEBEE'; // Color por defecto

    void enviarYCerrar() {
      if (controller.text.isNotEmpty || imagenSeleccionada != null) {
        enviarNota(
          controller.text.isEmpty ? '📷' : controller.text,
          imagen: imagenSeleccionada,
          color: colorSeleccionado,
        );
        Navigator.pop(context);
      }
    }

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Nueva Nota'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: controller,
                  decoration: const InputDecoration(
                    hintText: 'Escribe tu mensaje...',
                  ),
                  maxLines: 3,
                ),
                const SizedBox(height: 16),

                // Selector de colores
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Elige un color:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: coloresDisponibles.map((colorInfo) {
                    final bool seleccionado = colorSeleccionado == colorInfo['hex'];
                    return GestureDetector(
                      onTap: () {
                        setDialogState(() {
                          colorSeleccionado = colorInfo['hex'];
                        });
                      },
                      child: Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: colorInfo['color'],
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: seleccionado ? Colors.pink : Colors.grey.shade300,
                            width: seleccionado ? 3 : 1,
                          ),
                        ),
                        child: seleccionado
                            ? const Icon(Icons.check, color: Colors.pink)
                            : null,
                      ),
                    );
                  }).toList(),
                ),

                const SizedBox(height: 16),
                if (imagenSeleccionada != null) ...[
                  Image.file(
                    imagenSeleccionada!,
                    height: 150,
                  ),
                  TextButton(
                    onPressed: () {
                      setDialogState(() => imagenSeleccionada = null);
                    },
                    child: const Text('Quitar foto'),
                  ),
                ] else
                  OutlinedButton.icon(
                    icon: const Icon(Icons.image),
                    label: const Text('Adjuntar foto'),
                    onPressed: () async {
                      final XFile? foto = await _picker.pickImage(
                        source: ImageSource.gallery,
                        maxWidth: 1024,
                        maxHeight: 1024,
                        imageQuality: 85,
                      );
                      if (foto != null) {
                        print('📸 Imagen seleccionada: ${foto.path}');
                        setDialogState(() {
                          imagenSeleccionada = File(foto.path);
                        });
                      }
                    },
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: enviarYCerrar,
              child: const Text('Enviar'),
            ),
          ],
        ),
      ),
    );
  }

  Color hexToColor(String hexString) {
    final buffer = StringBuffer();
    if (hexString.length == 6 || hexString.length == 7) buffer.write('ff');
    buffer.write(hexString.replaceFirst('#', ''));
    return Color(int.parse(buffer.toString(), radix: 16));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(obtenerSaludo()),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: cargarNotas,
          ),
        ],
      ),
      body: cargando
          ? const Center(child: CircularProgressIndicator())
          : notas.isEmpty
          ? const Center(
        child: Text(
          'No hay notas aún\n¡Envía la primera! 💕',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 18, color: Colors.grey),
        ),
      )
          : RefreshIndicator(
        onRefresh: cargarNotas,
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: notas.length,
          itemBuilder: (context, index) {
            final nota = notas[index];
            final colorNota = nota['color'] ?? '#FFEBEE';

            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              color: hexToColor(colorNota),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (nota['tiene_imagen'] == true)
                    GestureDetector(
                      onTap: () {
                        print('🖼️ Abriendo imagen: $apiUrl${nota['imagen_url']}');
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => PantallaImagenCompleta(
                              imageUrl: '$apiUrl${nota['imagen_url']}',
                            ),
                          ),
                        );
                      },
                      child: ClipRRect(
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(12),
                          topRight: Radius.circular(12),
                        ),
                        child: Image.network(
                          '$apiUrl${nota['imagen_url']}',
                          width: double.infinity,
                          fit: BoxFit.cover,
                          loadingBuilder: (context, child, progress) {
                            if (progress == null) return child;
                            return const Center(
                              child: Padding(
                                padding: EdgeInsets.all(20),
                                child: CircularProgressIndicator(),
                              ),
                            );
                          },
                          errorBuilder: (context, error, stack) {
                            print('❌ Error cargando imagen: $error');
                            return const Icon(Icons.broken_image, size: 50);
                          },
                        ),
                      ),
                    ),
                  ListTile(
                    title: Text(nota['mensaje']),
                    subtitle: Text(
                      nota['fecha'],
                      style: const TextStyle(fontSize: 12),
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => eliminarNota(nota['id']),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: mostrarDialogoNuevaNota,
        child: const Icon(Icons.add),
      ),
    );
  }
}

class PantallaImagenCompleta extends StatelessWidget {
  final String imageUrl;

  const PantallaImagenCompleta({super.key, required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Center(
        child: InteractiveViewer(
          child: Image.network(imageUrl),
        ),
      ),
    );
  }
}