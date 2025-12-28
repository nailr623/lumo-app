import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

/// IPFS Storage Service - Decentralized file storage
/// FREE, UNLIMITED storage via IPFS network
class IPFSStorageService {
  static final IPFSStorageService _instance = IPFSStorageService._internal();
  factory IPFSStorageService() => _instance;
  IPFSStorageService._internal();

  // Free IPFS gateways
  static const List<String> _gateways = [
    'https://ipfs.io',
    'https://gateway.pinata.cloud',
    'https://cloudflare-ipfs.com',
    'https://dweb.link',
  ];

  // Free IPFS upload endpoints
  static const List<String> _uploadEndpoints = [
    'https://ipfs.infura.io:5001',
    // Add your own IPFS node if self-hosting
  ];

  String _currentGateway = _gateways[0];
  String _currentUploadEndpoint = _uploadEndpoints[0];

  /// Upload file to IPFS
  /// Returns IPFS hash (CID)
  Future<String> uploadFile(File file) async {
    try {
      final bytes = await file.readAsBytes();
      return await uploadBytes(bytes, file.path.split('/').last);
    } catch (e) {
      debugPrint('❌ Failed to upload file to IPFS: $e');
      rethrow;
    }
  }

  /// Upload bytes to IPFS
  Future<String> uploadBytes(Uint8List bytes, String filename) async {
    try {
      debugPrint('📤 Uploading to IPFS: $filename (${bytes.length} bytes)');

      // Try each upload endpoint
      for (final endpoint in _uploadEndpoints) {
        try {
          final uri = Uri.parse('$endpoint/api/v0/add');
          final request = http.MultipartRequest('POST', uri);
          
          request.files.add(
            http.MultipartFile.fromBytes(
              'file',
              bytes,
              filename: filename,
            ),
          );

          final response = await request.send();
          
          if (response.statusCode == 200) {
            final responseBody = await response.stream.bytesToString();
            final json = jsonDecode(responseBody);
            final hash = json['Hash'] as String;
            
            debugPrint('✅ Uploaded to IPFS: $hash');
            return hash;
          }
        } catch (e) {
          debugPrint('⚠️ Failed to upload to $endpoint: $e');
          continue;
        }
      }

      throw Exception('All IPFS upload endpoints failed');
    } catch (e) {
      debugPrint('❌ Failed to upload to IPFS: $e');
      rethrow;
    }
  }

  /// Get file URL from IPFS hash
  String getFileUrl(String hash) {
    return '$_currentGateway/ipfs/$hash';
  }

  /// Download file from IPFS
  Future<Uint8List> downloadFile(String hash) async {
    try {
      debugPrint('📥 Downloading from IPFS: $hash');

      // Try each gateway
      for (final gateway in _gateways) {
        try {
          final url = '$gateway/ipfs/$hash';
          final response = await http.get(Uri.parse(url));
          
          if (response.statusCode == 200) {
            debugPrint('✅ Downloaded from IPFS: $hash');
            return response.bodyBytes;
          }
        } catch (e) {
          debugPrint('⚠️ Failed to download from $gateway: $e');
          continue;
        }
      }

      throw Exception('All IPFS gateways failed');
    } catch (e) {
      debugPrint('❌ Failed to download from IPFS: $e');
      rethrow;
    }
  }

  /// Pin file to IPFS (keep it available)
  Future<void> pinFile(String hash) async {
    try {
      final uri = Uri.parse('$_currentUploadEndpoint/api/v0/pin/add?arg=$hash');
      final response = await http.post(uri);
      
      if (response.statusCode == 200) {
        debugPrint('✅ Pinned to IPFS: $hash');
      }
    } catch (e) {
      debugPrint('⚠️ Failed to pin to IPFS: $e');
    }
  }

  /// Unpin file from IPFS
  Future<void> unpinFile(String hash) async {
    try {
      final uri = Uri.parse('$_currentUploadEndpoint/api/v0/pin/rm?arg=$hash');
      final response = await http.post(uri);
      
      if (response.statusCode == 200) {
        debugPrint('✅ Unpinned from IPFS: $hash');
      }
    } catch (e) {
      debugPrint('⚠️ Failed to unpin from IPFS: $e');
    }
  }

  /// Check if file exists on IPFS
  Future<bool> fileExists(String hash) async {
    try {
      final url = '$_currentGateway/ipfs/$hash';
      final response = await http.head(Uri.parse(url));
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  /// Get file size from IPFS
  Future<int?> getFileSize(String hash) async {
    try {
      final url = '$_currentGateway/ipfs/$hash';
      final response = await http.head(Uri.parse(url));
      
      if (response.statusCode == 200) {
        return int.tryParse(response.headers['content-length'] ?? '0');
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// Set custom IPFS node (for self-hosting)
  void setCustomNode(String uploadEndpoint, String gateway) {
    _currentUploadEndpoint = uploadEndpoint;
    _currentGateway = gateway;
    debugPrint('✅ Custom IPFS node set: $uploadEndpoint');
  }

  /// Get current gateway
  String get currentGateway => _currentGateway;

  /// Get current upload endpoint
  String get currentUploadEndpoint => _currentUploadEndpoint;
}
