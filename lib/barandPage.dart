import 'package:barcodebarang/model/barangModel.dart';
import 'package:barcodebarang/service/barangService.dart';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:pretty_qr_code/pretty_qr_code.dart';

class BarangPage extends StatefulWidget {
  const BarangPage({super.key});

  @override
  State<BarangPage> createState() => _BarangPageState();
}

class _BarangPageState extends State<BarangPage>
    with SingleTickerProviderStateMixin {
  MobileScannerController cameraController = MobileScannerController();
  final TextEditingController _idController = TextEditingController();

  barangmodel? barang;
  String? _error;
  bool _isLoading = false;
  String? scannedCode;
  String? generatedQRData;

  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void reassemble() {
    super.reassemble();
    // Restart the camera for hot reload
    cameraController.start();
  }

  ///function fetch barang
  Future<void> _fetchBarang(String id) async {
    if (id.isEmpty) {
      setState(() {
        _error = 'ID cannot be empty';
      });
      return;
    }
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final fetchedBarang = await BarangService.fetchBarang(id);
      setState(() {
        barang = fetchedBarang;
      });
    } catch (e) {
      setState(() {
        _error = 'Failed to fetch barang: ${e.toString()}';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _onQRDetected(BarcodeCapture capture) {
    final List<Barcode> barcodes = capture.barcodes;
    for (final barcode in barcodes) {
      if (barcode.rawValue != null && scannedCode != barcode.rawValue) {
        setState(() {
          scannedCode = barcode.rawValue;
        });
        _fetchBarang(barcode.rawValue!);
        break;
      }
    }
  }

  // Generate QR code from input ID
  void _generateQRCode() async {
    final id = _idController.text.trim();
    if (id.isEmpty) {
      setState(() {
        _error = 'ID cannot be empty';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final fetchedBarang = await BarangService.fetchBarang(id);
      if (fetchedBarang != null) {
        setState(() {
          barang = fetchedBarang;
          generatedQRData = id; // You can customize this to include more data
        });
      } else {
        setState(() {
          _error = 'Barang tidak ditemukan';
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Failed to fetch barang: ${e.toString()}';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    cameraController.dispose();
    _tabController.dispose();
    _idController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.red,
        title: const Text('QR Code App', style: TextStyle(color: Colors.white)),
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.white,
          tabs: const [
            Tab(icon: Icon(Icons.qr_code), text: 'Generate QR'),
            Tab(icon: Icon(Icons.qr_code_scanner), text: 'Scan QR'),
          ],
        ),
        actions: [
          if (_tabController.index == 1) ...[
            IconButton(
              icon: Icon(Icons.flash_on, color: Colors.white),
              onPressed: () async {
                await cameraController.toggleTorch();
              },
            ),
            IconButton(
              icon: Icon(Icons.flip_camera_ios, color: Colors.white),
              onPressed: () async {
                await cameraController.switchCamera();
              },
            ),
          ],
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Tab 1: Generate QR Code
          _buildGenerateQRTab(),
          // Tab 2: Scan QR Code
          _buildScanQRTab(),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.red,
        onPressed: () async {
          if (_tabController.index == 0) {
            // Generate QR tab - Reset form
            _idController.clear();
            setState(() {
              generatedQRData = null;
              barang = null;
              _error = null;
            });
          } else {
            // Scan QR tab - Reset camera
            await cameraController.start();
            setState(() {
              scannedCode = null;
              barang = null;
              _error = null;
            });
          }
        },
        child: Icon(
          _tabController.index == 0 ? Icons.clear : Icons.camera_alt,
          color: Colors.white,
        ),
        tooltip: _tabController.index == 0 ? 'Clear Form' : 'Reset Scanner',
      ),
    );
  }

  // Build Generate QR Code Tab
  Widget _buildGenerateQRTab() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          TextField(
            controller: _idController,
            decoration: const InputDecoration(
              labelText: 'Masukkan ID Barang',
              hintText: 'Contoh: B001, B002, dll',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.inventory),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _isLoading ? null : _generateQRCode,
            icon: const Icon(Icons.qr_code),
            label: _isLoading
                ? const Text('Loading...')
                : const Text('Generate QR Code'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            ),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : SingleChildScrollView(
                    child: Column(
                      children: [
                        if (_error != null)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            margin: const EdgeInsets.only(bottom: 16),
                            decoration: BoxDecoration(
                              color: Colors.red[100],
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.red[300]!),
                            ),
                            child: Text(
                              _error!,
                              style: TextStyle(
                                color: Colors.red[800],
                                fontSize: 14,
                              ),
                            ),
                          ),
                        if (generatedQRData != null && barang != null) ...[
                          Card(
                            elevation: 4,
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                children: [
                                  const Text(
                                    'QR Code Generated',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  Container(
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(12),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.grey.withOpacity(0.2),
                                          spreadRadius: 2,
                                          blurRadius: 5,
                                        ),
                                      ],
                                    ),
                                    child: PrettyQrView.data(
                                      data: generatedQRData!,
                                      decoration: const PrettyQrDecoration(
                                        shape: PrettyQrSmoothSymbol(
                                          color: Colors.black,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    'QR Data: $generatedQRData',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          _buildBarangInfoCard(),
                        ],
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  // Build Scan QR Code Tab
  Widget _buildScanQRTab() {
    return Column(
      children: [
        Expanded(
          flex: 4,
          child: Stack(
            children: [
              MobileScanner(
                controller: cameraController,
                onDetect: _onQRDetected,
              ),
              // Custom overlay
              Center(
                child: Container(
                  width: 300,
                  height: 300,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.red, width: 3),
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              // Overlay instructions
              Positioned(
                bottom: 100,
                left: 20,
                right: 20,
                child: Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Arahkan kamera ke QR Code',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          flex: 2,
          child: Container(
            padding: const EdgeInsets.all(16.0),
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : SingleChildScrollView(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (scannedCode != null)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            margin: const EdgeInsets.only(bottom: 8),
                            decoration: BoxDecoration(
                              color: Colors.green[100],
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.green[300]!),
                            ),
                            child: Text(
                              'Scanned: $scannedCode',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.green[800],
                              ),
                            ),
                          ),
                        if (_error != null)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            margin: const EdgeInsets.only(bottom: 8),
                            decoration: BoxDecoration(
                              color: Colors.red[100],
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.red[300]!),
                            ),
                            child: Text(
                              _error!,
                              style: TextStyle(
                                color: Colors.red[800],
                                fontSize: 14,
                              ),
                            ),
                          ),
                        if (barang != null) _buildBarangInfoCard(),
                      ],
                    ),
                  ),
          ),
        ),
      ],
    );
  }

  // Build Barang Info Card (shared between both tabs)
  Widget _buildBarangInfoCard() {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Informasi Barang',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _buildInfoRow('ID', barang!.bARANGID ?? 'N/A'),
            _buildInfoRow('Nama', barang!.bARANGNAME ?? 'N/A'),
            _buildInfoRow('Gambar', barang!.bARANGIMAGE ?? 'N/A'),
            _buildInfoRow('Harga', barang!.bARANGPRICE ?? 'N/A'),
            if (barang!.bARANGDESC != null)
              _buildInfoRow('Deskripsi', barang!.bARANGDESC!),
          ],
        ),
      ),
    );
  }

  // Build Info Row (helper method)
  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}
