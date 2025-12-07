import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import 'package:flutter/services.dart';

import '../../core/app_export.dart';
import '../../services/signaling_service.dart';

class RoomSelectionScreen extends StatefulWidget {
  const RoomSelectionScreen({Key? key}) : super(key: key);

  @override
  State<RoomSelectionScreen> createState() => _RoomSelectionScreenState();
}

class _RoomSelectionScreenState extends State<RoomSelectionScreen> {
  final TextEditingController _roomIdController = TextEditingController();
  final SignalingService _signalingService = SignalingService();
  bool _isConnecting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _roomIdController.dispose();
    super.dispose();
  }

  Future<void> _createRoom() async {
    // Generate random room ID
    final roomId = 'room-${DateTime.now().millisecondsSinceEpoch}';
    
    // Show room ID and copy option
    _showRoomCreatedDialog(roomId);
  }

  void _showRoomCreatedDialog(String roomId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Room Created'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Share this Room ID with others:'),
            SizedBox(height: 2.h),
            Container(
              padding: EdgeInsets.all(3.w),
              decoration: BoxDecoration(
                color: AppTheme.lightTheme.primaryColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppTheme.lightTheme.primaryColor.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      roomId,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppTheme.lightTheme.primaryColor,
                          ),
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.copy),
                    onPressed: () => _copyRoomId(roomId),
                    tooltip: 'Copy Room ID',
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _joinRoom(roomId);
            },
            child: Text('Join Room'),
          ),
        ],
      ),
    );
  }

  Future<void> _joinRoom(String roomId) async {
    if (roomId.isEmpty) {
      setState(() {
        _errorMessage = 'Please enter a room ID';
      });
      return;
    }

    setState(() {
      _isConnecting = true;
      _errorMessage = null;
    });

    try {
      // Initialize signaling service if not already initialized
      if (!_signalingService.isConnected) {
        await _signalingService.initialize(
          baseUrl: const String.fromEnvironment(
            'SIGNALING_SERVER_URL',
            defaultValue: 'http://localhost:3000',
          ),
        );
      }

      // Generate user ID
      final userId = 'user-${DateTime.now().millisecondsSinceEpoch}';

      // Join room
      await _signalingService.joinRoom(roomId, userId);

      if (mounted) {
        // Navigate to video call interface
        Navigator.pushReplacementNamed(
          context,
          '/video-call-interface',
          arguments: {
            'roomId': roomId,
            'userId': userId,
            'isCaller': true, // First user is caller
          },
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Failed to join room: $e';
          _isConnecting = false;
        });
      }
    }
  }

  void _copyRoomId(String roomId) {
    Clipboard.setData(ClipboardData(text: roomId));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Room ID copied to clipboard'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('Join Video Call'),
        backgroundColor: AppTheme.lightTheme.colorScheme.surface,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(4.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(height: 4.h),

              // Header
              Text(
                'Video Call Room',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.lightTheme.primaryColor,
                    ),
                textAlign: TextAlign.center,
              ),

              SizedBox(height: 2.h),

              Text(
                'Create a new room or join an existing one',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                    ),
                textAlign: TextAlign.center,
              ),

              SizedBox(height: 6.h),

              // Create Room Button
              ElevatedButton.icon(
                onPressed: _isConnecting ? null : _createRoom,
                icon: Icon(Icons.add),
                label: Text('Create New Room'),
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 3.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),

              SizedBox(height: 4.h),

              // Divider
              Row(
                children: [
                  Expanded(child: Divider()),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 3.w),
                    child: Text(
                      'OR',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                          ),
                    ),
                  ),
                  Expanded(child: Divider()),
                ],
              ),

              SizedBox(height: 4.h),

              // Join Room Section
              Text(
                'Join Existing Room',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),

              SizedBox(height: 2.h),

              // Room ID Input
              TextField(
                controller: _roomIdController,
                decoration: InputDecoration(
                  labelText: 'Room ID',
                  hintText: 'Enter room ID',
                  prefixIcon: Icon(Icons.meeting_room),
                  suffixIcon: _roomIdController.text.isNotEmpty
                      ? IconButton(
                          icon: Icon(Icons.clear),
                          onPressed: () {
                            _roomIdController.clear();
                            setState(() {});
                          },
                        )
                      : null,
                ),
                onChanged: (_) => setState(() {}),
              ),

              SizedBox(height: 3.h),

              // Join Button
              ElevatedButton.icon(
                onPressed: _isConnecting || _roomIdController.text.isEmpty
                    ? null
                    : () => _joinRoom(_roomIdController.text.trim()),
                icon: Icon(Icons.video_call),
                label: Text('Join Room'),
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 3.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),

              // Error Message
              if (_errorMessage != null) ...[
                SizedBox(height: 3.h),
                Container(
                  padding: EdgeInsets.all(3.w),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.red.shade200),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.error_outline, color: Colors.red),
                      SizedBox(width: 2.w),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: TextStyle(color: Colors.red.shade900),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              // Loading Indicator
              if (_isConnecting) ...[
                SizedBox(height: 3.h),
                Center(
                  child: Column(
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 2.h),
                      Text(
                        'Connecting to room...',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ],

              SizedBox(height: 4.h),

              // Info Card
              Container(
                padding: EdgeInsets.all(4.w),
                decoration: BoxDecoration(
                  color: AppTheme.lightTheme.primaryColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppTheme.lightTheme.primaryColor.withValues(alpha: 0.3),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: AppTheme.lightTheme.primaryColor,
                        ),
                        SizedBox(width: 2.w),
                        Text(
                          'How to Test',
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                color: AppTheme.lightTheme.primaryColor,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ],
                    ),
                    SizedBox(height: 2.h),
                    _buildInfoItem('1. Start signaling server: cd backend && npm start'),
                    _buildInfoItem('2. Create a room on first device'),
                    _buildInfoItem('3. Share room ID with second device'),
                    _buildInfoItem('4. Join same room on second device'),
                    _buildInfoItem('5. Video call will start automatically'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoItem(String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 1.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('• ', style: TextStyle(fontSize: 16.sp)),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

