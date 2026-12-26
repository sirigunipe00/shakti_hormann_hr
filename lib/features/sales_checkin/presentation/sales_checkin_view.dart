import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/hr_palette.dart';
import '../../../core/utils/hr_format.dart';
import '../../auth/domain/entities/session_user.dart';
import '../../hr/domain/entities/hr_models.dart';

class SalesCheckinView extends StatefulWidget {
  const SalesCheckinView({
    super.key,
    required this.palette,
    required this.user,
    required this.logType,
    required this.stampedAt,
    required this.photoPath,
    required this.latitude,
    required this.longitude,
    required this.locationLabel,
    required this.locating,
    required this.dayComplete,
    required this.checkIn,
    required this.checkOut,
    required this.onSelectLogType,
    required this.onCapturePhoto,
    required this.onRefreshLocation,
  });

  final HrPalette palette;
  final SessionUser user;
  final String logType;
  final DateTime? stampedAt;
  final String? photoPath;
  final double? latitude;
  final double? longitude;
  final String locationLabel;
  final bool locating;
  final bool dayComplete;
  final CheckinRecord? checkIn;
  final CheckinRecord? checkOut;
  final ValueChanged<String> onSelectLogType;
  final VoidCallback onCapturePhoto;
  final VoidCallback onRefreshLocation;

  @override
  State<SalesCheckinView> createState() => _SalesCheckinViewState();
}

class _SalesCheckinViewState extends State<SalesCheckinView> {
  late DateTime _now;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _now = DateTime.now();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = widget.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _employeeCard(palette),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: Text(
                HrFormat.isoDate(_now),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: palette.ink,
                ),
              ),
            ),
            Text(
              _clock(_now),
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: palette.ink,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        if (widget.dayComplete)
          _completedCard(palette)
        else ...[
          _modeToggle(palette),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _metric(
                  'TIME',
                  widget.stampedAt == null
                      ? '--:--'
                      : _clock(widget.stampedAt!),
                ),
              ),
              Expanded(
                child: _metric(
                  'DATE',
                  _dateLabel(widget.stampedAt ?? _now),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Capture Live Photo',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: palette.ink,
            ),
          ),
          const SizedBox(height: 8),
          _photoBox(palette),
          const SizedBox(height: 16),
          _locationHeader(palette),
          const SizedBox(height: 8),
          _locationCard(palette),
        ],
      ],
    );
  }

  Widget _employeeCard(HrPalette palette) {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: AppColors.navy.withOpacity(0.10),
                child: Text(
                  widget.user.employeeName.isEmpty
                      ? '?'
                      : widget.user.employeeName[0].toUpperCase(),
                  style: const TextStyle(
                    color: AppColors.navy,
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.user.employeeName,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: palette.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Emp ID: ${widget.user.employeeId}',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w400,
                        color: palette.mut,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  widget.user.company,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    color: palette.mut,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  widget.user.email,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: palette.pri,
                  ),
                ),
              ),
            ],
          ),
          if (widget.user.designation.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.navy.withOpacity(0.08),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                widget.user.designation,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColors.navy,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _completedCard(HrPalette palette) {
    return _card(
      child: Column(
        children: [
          _detailRow(palette, 'Check-in', _recordTime(widget.checkIn)),
          const SizedBox(height: 10),
          _detailRow(
            palette,
            'Check-in location',
            _completedLocation(widget.checkIn),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 1, color: AppColors.border),
          ),
          _detailRow(palette, 'Check-out', _recordTime(widget.checkOut)),
          const SizedBox(height: 10),
          _detailRow(
            palette,
            'Check-out location',
            _completedLocation(widget.checkOut),
          ),
        ],
      ),
    );
  }

  String _completedLocation(CheckinRecord? record) {
    final recorded = _recordLocation(record);
    if (recorded.isNotEmpty) return recorded;
    return widget.locationLabel;
  }

  Widget _modeToggle(HrPalette palette) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          _modeButton('IN', 'Check-in'),
          _modeButton('OUT', 'Check-out'),
        ],
      ),
    );
  }

  Widget _photoBox(HrPalette palette) {
    return GestureDetector(
      onTap: widget.onCapturePhoto,
      child: Container(
        height: 128,
        decoration: BoxDecoration(
          color: palette.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: widget.photoPath == null
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.photo_camera_outlined,
                      size: 32, color: palette.pri),
                  const SizedBox(height: 8),
                  Text(
                    'Tap to Capture',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: palette.ink,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'LIVE CAPTURE ONLY',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFFB45309),
                    ),
                  ),
                ],
              )
            : Stack(
                fit: StackFit.expand,
                children: [
                  Image.file(File(widget.photoPath!), fit: BoxFit.cover),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Container(
                      width: double.infinity,
                      color: Colors.black54,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: const Text(
                        'Tap to recapture',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _locationHeader(HrPalette palette) {
    return Row(
      children: [
        Expanded(
          child: Text(
            'Location Details',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: palette.ink,
            ),
          ),
        ),
        if (widget.latitude != null && widget.longitude != null)
          Text(
            'GPS VERIFIED',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: palette.pri,
            ),
          ),
      ],
    );
  }

  Widget _locationCard(HrPalette palette, {bool showRefresh = true}) {
    return _card(
      child: Row(
        children: [
          Icon(Icons.location_on_outlined, color: palette.pri),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'COORDINATES',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: palette.mut,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  widget.locationLabel,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: palette.ink,
                  ),
                ),
              ],
            ),
          ),
          if (showRefresh)
            GestureDetector(
              onTap: widget.locating ? null : widget.onRefreshLocation,
              child: widget.locating
                  ? SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: palette.pri,
                      ),
                    )
                  : Icon(Icons.refresh, color: palette.pri),
            ),
        ],
      ),
    );
  }

  Widget _detailRow(HrPalette palette, String label, String value) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w400,
              color: palette.mut,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: palette.ink,
          ),
        ),
      ],
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: widget.palette.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: child,
    );
  }

  Widget _modeButton(String value, String label) {
    final selected = widget.logType == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => widget.onSelectLogType(value),
        child: Container(
          height: 42,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? AppColors.navy : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: selected ? Colors.white : widget.palette.ink,
            ),
          ),
        ),
      ),
    );
  }

  Widget _metric(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: widget.palette.mut,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: widget.palette.ink,
          ),
        ),
      ],
    );
  }

  String _clock(DateTime value) {
    final hour = value.hour % 12 == 0 ? 12 : value.hour % 12;
    final minute = value.minute.toString().padLeft(2, '0');
    final suffix = value.hour >= 12 ? 'PM' : 'AM';
    return '${hour.toString().padLeft(2, '0')}:$minute $suffix';
  }

  String _dateLabel(DateTime value) {
    return '${HrFormat.monthShort[value.month - 1]} ${value.day}, ${value.year}';
  }

  String _recordTime(CheckinRecord? record) {
    if (record == null || record.time.isEmpty) return '--:--';
    return HrFormat.timeLabel(record.time).toUpperCase();
  }

  String _recordLocation(CheckinRecord? record) {
    if (record == null) return '';
    if (record.latitude == 0 && record.longitude == 0) return '';
    final ns = record.latitude >= 0 ? 'N' : 'S';
    final ew = record.longitude >= 0 ? 'E' : 'W';
    return '${record.latitude.abs().toStringAsFixed(4)}° $ns, ${record.longitude.abs().toStringAsFixed(4)}° $ew';
  }
}
