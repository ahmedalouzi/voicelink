import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../services/reels_service.dart';
import './widgets/privacy_selector_widget.dart';
import './widgets/video_preview_widget.dart';

class PremiumReelsSharingScreen extends StatefulWidget {
  const PremiumReelsSharingScreen({Key? key}) : super(key: key);

  @override
  State<PremiumReelsSharingScreen> createState() =>
      _PremiumReelsSharingScreenState();
}

class _PremiumReelsSharingScreenState extends State<PremiumReelsSharingScreen> {
  final ReelsService _reelsService = ReelsService();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  File? _selectedVideo;
  File? _selectedThumbnail;
  bool _isUploading = false;
  String _selectedPrivacy = 'friends';
  int _videoDuration = 0;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickVideo() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.video,
        allowMultiple: false,
      );

      if (result != null && result.files.single.path != null) {
        setState(() {
          _selectedVideo = File(result.files.single.path!);
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error selecting video: $e')),
      );
    }
  }

  Future<void> _pickThumbnail() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        allowMultiple: false,
      );

      if (result != null && result.files.single.path != null) {
        setState(() {
          _selectedThumbnail = File(result.files.single.path!);
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error selecting thumbnail: $e')),
      );
    }
  }

  Future<void> _uploadReel() async {
    if (_selectedVideo == null || _titleController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select video and enter title')),
      );
      return;
    }

    setState(() => _isUploading = true);

    try {
      // Upload video
      final videoPath = await _reelsService.uploadReelVideo(_selectedVideo!);

      // Upload thumbnail if selected
      String? thumbnailPath;
      if (_selectedThumbnail != null) {
        thumbnailPath =
            await _reelsService.uploadReelVideo(_selectedThumbnail!);
      }

      // Create reel
      await _reelsService.createReel(
        videoPath: videoPath,
        thumbnailPath: thumbnailPath ?? '',
        title: _titleController.text,
        description: _descriptionController.text,
        duration: _videoDuration,
        privacy: _selectedPrivacy,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Reel shared successfully!')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error sharing reel: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isUploading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      body: Stack(
        children: [
          // Premium gradient background
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  const Color(0xFF1A1A1A),
                  const Color(0xFF0A0A0A),
                  const Color(0xFF2D1B4E).withAlpha(77),
                ],
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                // Premium header
                _buildHeader(),

                // Content
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(3.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Video preview or picker
                        _buildVideoSection(),

                        SizedBox(height: 3.h),

                        // Title input
                        _buildTitleInput(),

                        SizedBox(height: 2.h),

                        // Description input
                        _buildDescriptionInput(),

                        SizedBox(height: 2.h),

                        // Thumbnail picker
                        _buildThumbnailPicker(),

                        SizedBox(height: 2.h),

                        // Privacy selector
                        PrivacySelectorWidget(
                          selectedPrivacy: _selectedPrivacy,
                          onPrivacyChanged: (privacy) {
                            setState(() => _selectedPrivacy = privacy);
                          },
                        ),

                        SizedBox(height: 3.h),

                        // Share button
                        _buildShareButton(),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Loading overlay
          if (_isUploading)
            Container(
              color: Colors.black.withAlpha(179),
              child: const Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.amber),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: Colors.black.withAlpha(77),
        border: Border(
          bottom: BorderSide(
            color: Colors.amber.withAlpha(51),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.close, color: Colors.white),
          ),
          SizedBox(width: 3.w),
          Text(
            'Create Premium Reel',
            style: GoogleFonts.playfairDisplay(
              fontSize: 20.sp,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVideoSection() {
    if (_selectedVideo != null) {
      return VideoPreviewWidget(
        videoFile: _selectedVideo!,
        onRemove: () => setState(() => _selectedVideo = null),
      );
    }

    return GestureDetector(
      onTap: _pickVideo,
      child: Container(
        height: 50.h,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            colors: [
              Colors.amber.withAlpha(26),
              Colors.purple.withAlpha(26),
            ],
          ),
          border: Border.all(
            color: Colors.amber.withAlpha(77),
            width: 2,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.video_library_rounded,
              size: 15.w,
              color: Colors.amber,
            ),
            SizedBox(height: 2.h),
            Text(
              'Tap to select video',
              style: GoogleFonts.poppins(
                fontSize: 14.sp,
                color: Colors.white70,
              ),
            ),
            SizedBox(height: 1.h),
            Text(
              'Max 100MB • MP4, MOV, WEBM',
              style: GoogleFonts.poppins(
                fontSize: 10.sp,
                color: Colors.white38,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTitleInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Title',
          style: GoogleFonts.poppins(
            fontSize: 12.sp,
            color: Colors.white70,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 1.h),
        TextField(
          controller: _titleController,
          style: GoogleFonts.poppins(color: Colors.white),
          maxLength: 50,
          decoration: InputDecoration(
            hintText: 'Give your reel a catchy title',
            hintStyle: GoogleFonts.poppins(color: Colors.white38),
            filled: true,
            fillColor: Colors.white.withAlpha(13),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.amber.withAlpha(77)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.white.withAlpha(26)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.amber, width: 2),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDescriptionInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Description',
          style: GoogleFonts.poppins(
            fontSize: 12.sp,
            color: Colors.white70,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 1.h),
        TextField(
          controller: _descriptionController,
          style: GoogleFonts.poppins(color: Colors.white),
          maxLines: 3,
          maxLength: 200,
          decoration: InputDecoration(
            hintText: 'Add a description (optional)',
            hintStyle: GoogleFonts.poppins(color: Colors.white38),
            filled: true,
            fillColor: Colors.white.withAlpha(13),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.amber.withAlpha(77)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.white.withAlpha(26)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.amber, width: 2),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildThumbnailPicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Thumbnail',
          style: GoogleFonts.poppins(
            fontSize: 12.sp,
            color: Colors.white70,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 1.h),
        GestureDetector(
          onTap: _pickThumbnail,
          child: Container(
            height: 20.h,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: Colors.white.withAlpha(13),
              border: Border.all(
                color: Colors.white.withAlpha(26),
              ),
              image: _selectedThumbnail != null
                  ? DecorationImage(
                      image: FileImage(_selectedThumbnail!),
                      fit: BoxFit.cover,
                    )
                  : null,
            ),
            child: _selectedThumbnail == null
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.add_photo_alternate_rounded,
                        size: 10.w,
                        color: Colors.amber,
                      ),
                      SizedBox(height: 1.h),
                      Text(
                        'Add thumbnail',
                        style: GoogleFonts.poppins(
                          fontSize: 11.sp,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  )
                : null,
          ),
        ),
      ],
    );
  }

  Widget _buildShareButton() {
    return SizedBox(
      width: double.infinity,
      height: 6.h,
      child: ElevatedButton(
        onPressed: _isUploading ? null : _uploadReel,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.amber,
          disabledBackgroundColor: Colors.grey,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: _isUploading
            ? const CircularProgressIndicator(color: Colors.black)
            : Text(
                'Share Reel',
                style: GoogleFonts.poppins(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
      ),
    );
  }
}
