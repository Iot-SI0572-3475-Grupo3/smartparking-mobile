import 'dart:async';
import 'package:flutter/material.dart';
import '../utils/app_colors.dart';

class TimerWidget extends StatefulWidget {
  final DateTime startTime;
  final bool isCountdown;
  final DateTime? deadlineTime;

  const TimerWidget({
    Key? key,
    required this.startTime,
    this.isCountdown = false,
    this.deadlineTime,
  }) : super(key: key);

  @override
  State<TimerWidget> createState() => _TimerWidgetState();


}

class _TimerWidgetState extends State<TimerWidget> {
  late Timer _timer;
  Duration _elapsed = Duration.zero;

  @override
  void initState() {
    super.initState();
    _updateTime();
    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      _updateTime();
    });
  }

  void _updateTime() {
    setState(() {
      if (widget.isCountdown && widget.deadlineTime != null) {
        final remaining = widget.deadlineTime!.difference(DateTime.now());
        _elapsed = remaining.isNegative ? Duration.zero : remaining;
      } else {
        _elapsed = DateTime.now().difference(widget.startTime);
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  String get _formattedTime {
    if (widget.isCountdown) {
      final minutes = _elapsed.inMinutes.toString().padLeft(2, '0');
      final seconds = (_elapsed.inSeconds % 60).toString().padLeft(2, '0');
      return '$minutes:$seconds';
    } else {
      final hours = _elapsed.inHours.toString().padLeft(2, '0');
      final minutes = (_elapsed.inMinutes % 60).toString().padLeft(2, '0');
      final seconds = (_elapsed.inSeconds % 60).toString().padLeft(2, '0');
      return '$hours:$minutes:$seconds';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: Colors.white.withOpacity(0.3),
          width: 1.5,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            widget.isCountdown ? Icons.timer_outlined : Icons.access_time,
            color: Colors.white,
            size: 36,
          ),
          SizedBox(height: 16),
          Text(
            _formattedTime,
            style: TextStyle(
              fontSize: 48,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              fontFamily: 'Inter',
              letterSpacing: 3,
            ),
          ),
          SizedBox(height: 12),
          Column(
            children: [
              Text(
                widget.isCountdown ? 'Tiempo restante' : 'Tiempo transcurrido',
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.white.withOpacity(0.95),
                  fontWeight: FontWeight.w500,
                  fontFamily: 'Inter',
                ),
              ),
              // 🔥 NUEVO: Mostrar hora de inicio
              if (!widget.isCountdown) ...[
                SizedBox(height: 8),
                Text(
                  'Iniciaste: ${_formatStartTime()}',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.white.withOpacity(0.85),
                    fontFamily: 'Inter',
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  String _formatStartTime() {
    final hour = widget.startTime.hour.toString().padLeft(2, '0');
    final minute = widget.startTime.minute.toString().padLeft(2, '0');
    final period = widget.startTime.hour >= 12 ? 'p.m.' : 'a.m.';
    return '$hour:$minute $period';
  }
}