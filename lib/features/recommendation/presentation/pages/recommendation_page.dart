import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/map_helper.dart';
import '../../../recommendation/data/place_service.dart';
import '../../../recommendation/domain/ai_chat_engine.dart';
import '../../../recommendation/domain/place_suggestion.dart';

class RecommendationPage extends StatefulWidget {
  const RecommendationPage({super.key});

  @override
  State<RecommendationPage> createState() => _RecommendationPageState();
}

class _RecommendationPageState extends State<RecommendationPage> {
  final _placeService = PlaceService();
  final _expenseController = TextEditingController();
  final _groupController = TextEditingController(text: '3');
  final _chatController = TextEditingController();
  final _aiEngine = AiChatEngine();
  final List<ChatMessage> _messages = [];
  late GoogleMapController _mapController;
  bool _mapReady = false;
  bool _loading = true;
  Position? _currentPosition;
  List<PlaceSuggestion> _places = [];
  PlaceSuggestion? _selectedPlace;
  double _totalBudget = 0;

  @override
  void initState() {
    super.initState();
    _fetchLocationAndPlaces();
  }

  @override
  void dispose() {
    _expenseController.dispose();
    _groupController.dispose();
    _chatController.dispose();
    super.dispose();
  }

  Future<void> _fetchLocationAndPlaces() async {
    setState(() {
      _loading = true;
    });
    try {
      final position = await _placeService.getCurrentPosition();
      final places = await _placeService.fetchNearbyPlaces(position);
      setState(() {
        _currentPosition = position;
        _places = places;
        _totalBudget = 0;
        _messages.clear();
        _messages.add(const ChatMessage(role: ChatRole.ai, text: 'Halo! Saya AI Nongkrong kamu. Saya akan bantu temukan tempat nyata, tampilkan menu, dan hitung anggaran sampai selesai.'));
      });
    } catch (error) {
      setState(() {
        _messages.add(const ChatMessage(role: ChatRole.ai, text: 'Tidak dapat mengambil lokasi. Pastikan izin GPS sudah diaktifkan.'));
      });
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  void _onPlaceSelected(PlaceSuggestion place) {
    setState(() {
      _selectedPlace = place;
      _messages.add(ChatMessage(role: ChatRole.user, text: 'Saya pilih ${place.name} untuk nongkrong bersama teman.'));
      _messages.add(ChatMessage(
        role: ChatRole.ai,
        text: _aiEngine.generateResponse(
          'Saya memilih tempat ini',
          _places,
          place,
          _totalBudget,
          int.tryParse(_groupController.text) ?? 1,
          _currentPosition != null,
          _currentPosition?.latitude ?? 0,
          _currentPosition?.longitude ?? 0,
        ),
      ));
    });
    _moveMap(place);
  }

  void _moveMap(PlaceSuggestion place) {
    if (!_mapReady) return;
    _mapController.animateCamera(CameraUpdate.newLatLngZoom(LatLng(place.latitude, place.longitude), 15));
  }

  Future<void> _finishHangout() async {
    if (_selectedPlace == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pilih dulu tempat nongkrongnya.')));
      return;
    }
    final expense = int.tryParse(_expenseController.text.replaceAll(RegExp('[^0-9]'), '')) ?? 0;
    final group = int.tryParse(_groupController.text.replaceAll(RegExp('[^0-9]'), '')) ?? 1;
    if (expense <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Masukkan total pengeluaran terlebih dahulu.')));
      return;
    }

    if (_totalBudget <= 0) {
      _totalBudget = expense.toDouble();
    }

    final perPerson = (expense / group).round();
    final nextSuggestion = _places.firstWhere(
      (place) => place.id != _selectedPlace!.id,
      orElse: () => _selectedPlace!,
    );
    final remaining = (_totalBudget - expense).clamp(0, double.infinity);
    setState(() {
      _messages.add(ChatMessage(role: ChatRole.user, text: 'Pengeluaran total ${CurrencyFormatter.format(expense)} untuk $group orang.'));
      _messages.add(ChatMessage(
        role: ChatRole.ai,
        text: '''Kamu telah selesai nongkrong di ${_selectedPlace!.name}.
Total pengeluaran: ${CurrencyFormatter.format(expense)}.
Jika total anggaran yang tersedia ${CurrencyFormatter.format(_totalBudget)}, maka sisa saldo sekitar ${CurrencyFormatter.format(remaining)}.
Rata-rata per orang ${CurrencyFormatter.format(perPerson)}.
Rekomendasi selanjutnya: ${nextSuggestion.name}. Menu unggulan di sana adalah ${nextSuggestion.menu.first.name} seharga ${CurrencyFormatter.format(nextSuggestion.menu.first.price)}.''',
      ));
      _selectedPlace = nextSuggestion;
      _expenseController.clear();
      _moveMap(nextSuggestion);
    });
  }

  Widget _buildMapSection() {
    if (_currentPosition == null) {
      return SizedBox(
        height: 240,
        child: Center(
          child: Text('Memuat lokasi...', style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: AppColors.textSecondary)),
        ),
      );
    }

    if (kIsWeb && !isGoogleMapsAvailable) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(AppDimensions.radiusCard),
        child: Container(
          color: AppColors.surface,
          height: 260,
          padding: const EdgeInsets.all(AppDimensions.paddingLarge),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Icon(Icons.map, size: 48, color: AppColors.electricBlue),
              const SizedBox(height: 16),
              Text(
                'Peta belum tersedia di web. Tambahkan Google Maps API key di web/index.html lalu muat ulang aplikasi.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      );
    }

    final markers = <Marker>{
      Marker(
        markerId: const MarkerId('user'),
        position: LatLng(_currentPosition!.latitude, _currentPosition!.longitude),
        infoWindow: const InfoWindow(title: 'Posisi saya'),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
      ),
    };
    if (_selectedPlace != null) {
      markers.add(Marker(
        markerId: MarkerId(_selectedPlace!.id),
        position: LatLng(_selectedPlace!.latitude, _selectedPlace!.longitude),
        infoWindow: InfoWindow(title: _selectedPlace!.name),
      ));
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppDimensions.radiusCard),
      child: SizedBox(
        height: 260,
        child: GoogleMap(
          initialCameraPosition: CameraPosition(
            target: LatLng(_currentPosition!.latitude, _currentPosition!.longitude),
            zoom: 14,
          ),
          markers: markers,
          myLocationEnabled: true,
          myLocationButtonEnabled: true,
          onMapCreated: (controller) {
            _mapController = controller;
            _mapReady = true;
          },
        ),
      ),
    );
  }

  double _distanceToPlace(PlaceSuggestion place) {
    if (_currentPosition == null) {
      return 0;
    }
    final meters = Geolocator.distanceBetween(
      _currentPosition!.latitude,
      _currentPosition!.longitude,
      place.latitude,
      place.longitude,
    );
    return meters / 1000;
  }

  Widget _buildPlaceCard(PlaceSuggestion place) {
    return InkWell(
      onTap: () => _onPlaceSelected(place),
      borderRadius: BorderRadius.circular(AppDimensions.radiusCard),
      child: Container(
        margin: const EdgeInsets.only(bottom: 18),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppDimensions.radiusCard),
          boxShadow: [
            BoxShadow(color: const Color.fromRGBO(0, 0, 0, 0.12), blurRadius: AppDimensions.elevationMedium, offset: const Offset(0, 8)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                CachedNetworkImage(
                  imageUrl: place.photoUrl,
                  height: 200,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => const SizedBox(height: 200, child: Center(child: CircularProgressIndicator())),
                  errorWidget: (context, url, error) => Container(
                    height: 200,
                    color: AppColors.backgroundSecondary,
                    child: const Center(child: Icon(Icons.broken_image, color: Colors.white54, size: 32)),
                  ),
                ),
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, const Color.fromRGBO(11, 18, 32, 0.78)],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  right: 16,
                  top: 16,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xD91F2D4A),
                      borderRadius: BorderRadius.circular(AppDimensions.radiusButton),
                    ),
                    child: Text('${place.rating} ★', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white, fontWeight: FontWeight.w700)),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(AppDimensions.paddingLarge),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(place.name, style: Theme.of(context).textTheme.titleLarge?.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  Text(place.address, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary, height: 1.4)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.backgroundSecondary,
                          borderRadius: BorderRadius.circular(AppDimensions.radiusInput),
                        ),
                        child: Text(List.filled(place.priceLevel, '฿').join(), style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textPrimary)),
                      ),
                      const SizedBox(width: 10),
                      Text('${_distanceToPlace(place).toStringAsFixed(1)} km dari Anda', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text('Menu rekomendasi', style: Theme.of(context).textTheme.titleMedium?.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: place.menu.map((item) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(child: Text(item.name, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary))),
                            Text(CurrencyFormatter.format(item.price), style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _sendChatMessage(String text) {
    if (text.trim().isEmpty) return;
    final input = text.trim();
    _chatController.clear();
    final group = int.tryParse(_groupController.text.replaceAll(RegExp('[^0-9]'), '')) ?? 1;
    final response = _aiEngine.generateResponse(
      input,
      _places,
      _selectedPlace,
      _totalBudget,
      group,
      _currentPosition != null,
      _currentPosition?.latitude ?? 0,
      _currentPosition?.longitude ?? 0,
    );
    setState(() {
      _messages.add(ChatMessage(role: ChatRole.user, text: input));
      _messages.add(ChatMessage(role: ChatRole.ai, text: response));
    });
  }

  Widget _buildChatBubble(ChatMessage message) {
    final isAi = message.role == ChatRole.ai;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(AppDimensions.paddingMedium),
      decoration: BoxDecoration(
        color: isAi ? AppColors.backgroundSecondary : AppColors.surface,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(AppDimensions.radiusMedium),
          topRight: Radius.circular(AppDimensions.radiusMedium),
          bottomLeft: Radius.circular(isAi ? AppDimensions.radiusMedium : 4),
          bottomRight: Radius.circular(isAi ? 4 : AppDimensions.radiusMedium),
        ),
      ),
      child: Text(
        message.text,
        style: TextStyle(color: isAi ? AppColors.textMuted : AppColors.textPrimary, height: 1.5),
      ),
    );
  }

  Widget _buildChatInput() {
    return SafeArea(
      top: false,
      child: Container(
        color: AppColors.surfaceElevated,
        padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingLarge, vertical: 14),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _chatController,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Tanyakan ke AI Nongkrong...',
                  hintStyle: const TextStyle(color: Colors.white54),
                  filled: true,
                  fillColor: AppColors.backgroundSecondary,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppDimensions.radiusButton),
                    borderSide: BorderSide.none,
                  ),
                ),
                onSubmitted: _sendChatMessage,
              ),
            ),
            const SizedBox(width: 12),
            InkWell(
              onTap: () => _sendChatMessage(_chatController.text),
              borderRadius: BorderRadius.circular(AppDimensions.radiusButton),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.coralRed,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusButton),
                ),
                child: const Icon(Icons.send, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryTile(String title, String value, {Color? valueColor}) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(AppDimensions.paddingLarge),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppDimensions.radiusCard),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary)),
            const SizedBox(height: 8),
            Text(value, style: Theme.of(context).textTheme.titleMedium?.copyWith(color: valueColor ?? AppColors.textPrimary, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      appBar: AppBar(
        title: const Text('AI Rekomendasi Nongkrong'),
        backgroundColor: AppColors.surfaceElevated,
        actions: [
          IconButton(
            onPressed: _fetchLocationAndPlaces,
            icon: const Icon(Icons.location_searching),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingMedium, vertical: AppDimensions.paddingMedium),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Rekomendasi Nongkrong Premium', style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  Text(
                    'Temukan tempat nongkrong terbaik, atur anggaran, dan ngobrol dengan AI personal untuk rencana yang lebih cerdas.',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: AppColors.textSecondary, height: 1.6),
                  ),
                  const SizedBox(height: 24),
                  if (_currentPosition != null) ...[
                    Row(
                      children: [
                        _buildSummaryTile('Koordinat', '${_currentPosition!.latitude.toStringAsFixed(4)}, ${_currentPosition!.longitude.toStringAsFixed(4)}'),
                        const SizedBox(width: 16),
                        _buildSummaryTile('Tempat Tersedia', '${_places.length} pilihan', valueColor: AppColors.electricBlue),
                      ],
                    ),
                    const SizedBox(height: 24),
                    _buildMapSection(),
                    const SizedBox(height: 24),
                  ],
                  Text('Pilihan tempat sesi ini', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 12),
                  if (_places.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppDimensions.paddingLarge),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(AppDimensions.radiusCard),
                      ),
                      child: Text('Tidak ada rekomendasi. Coba muat ulang lokasi.', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary)),
                    )
                  else
                    Column(children: _places.map(_buildPlaceCard).toList()),
                  if (_selectedPlace != null) ...[
                    const SizedBox(height: 16),
                    Text('Ringkasan Perjalanan', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppDimensions.paddingLarge),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(AppDimensions.radiusCard),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Lokasi terpilih: ${_selectedPlace!.name}', style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 14),
                          TextField(
                            controller: _groupController,
                            keyboardType: TextInputType.number,
                            style: const TextStyle(color: Colors.white),
                            decoration: const InputDecoration(
                              labelText: 'Jumlah teman',
                              labelStyle: TextStyle(color: Colors.white70),
                            ),
                          ),
                          const SizedBox(height: 14),
                          TextField(
                            controller: _expenseController,
                            keyboardType: TextInputType.number,
                            style: const TextStyle(color: Colors.white),
                            decoration: const InputDecoration(
                              labelText: 'Total anggaran nongkrong saat ini (Rp)',
                              labelStyle: TextStyle(color: Colors.white70),
                            ),
                          ),
                          const SizedBox(height: 18),
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () {
                                    setState(() {
                                      _totalBudget = int.tryParse(_expenseController.text.replaceAll(RegExp('[^0-9]'), ''))?.toDouble() ?? 0;
                                    });
                                  },
                                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.electricBlue),
                                  child: const Text('Set Anggaran'),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: _finishHangout,
                                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.coralRed),
                                  child: const Text('Selesai Nongkrong'),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppDimensions.paddingLarge),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(AppDimensions.radiusCard),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Chat AI', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 12),
                        ..._messages.map(_buildChatBubble).toList(),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
      bottomNavigationBar: _loading ? null : _buildChatInput(),
    );
  }
}

enum ChatRole { user, ai }

class ChatMessage {
  final ChatRole role;
  final String text;

  const ChatMessage({required this.role, required this.text});
}
