import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sizer/sizer.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../models/premium_reel_model.dart';

class ReelsGridWidget extends StatelessWidget {
  final List<PremiumReelModel> reels;

  const ReelsGridWidget({
    Key? key,
    required this.reels,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (reels.isEmpty) {
      return _buildEmptyState();
    }

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.w),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 3.w,
          mainAxisSpacing: 3.w,
          childAspectRatio: 0.75,
        ),
        itemCount: reels.length,
        itemBuilder: (context, index) {
          return _buildReelCard(reels[index]);
        },
      ),
    );
  }

  Widget _buildReelCard(PremiumReelModel reel) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.amber.withAlpha(51),
            Colors.purple.withAlpha(51),
          ],
        ),
        border: Border.all(
          color: Colors.amber.withAlpha(77),
          width: 1,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Thumbnail
            if (reel.thumbnailUrl != null && reel.thumbnailUrl!.isNotEmpty)
              CachedNetworkImage(
                imageUrl: reel.thumbnailUrl!,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  color: Colors.grey[900],
                  child: const Center(
                    child: CircularProgressIndicator(color: Colors.amber),
                  ),
                ),
                errorWidget: (context, url, error) =>
                    _buildThumbnailPlaceholder(),
              )
            else
              _buildThumbnailPlaceholder(),

            // Gradient overlay
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withAlpha(204),
                  ],
                ),
              ),
            ),

            // Reel info
            Positioned(
              bottom: 2.h,
              left: 2.w,
              right: 2.w,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    reel.title,
                    style: GoogleFonts.poppins(
                      fontSize: 11.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 1.h),
                  Row(
                    children: [
                      Icon(
                        Icons.visibility_rounded,
                        size: 4.w,
                        color: Colors.white70,
                      ),
                      SizedBox(width: 1.w),
                      Text(
                        '${reel.viewCount}',
                        style: GoogleFonts.poppins(
                          fontSize: 9.sp,
                          color: Colors.white70,
                        ),
                      ),
                      SizedBox(width: 3.w),
                      Icon(
                        Icons.favorite_rounded,
                        size: 4.w,
                        color: Colors.white70,
                      ),
                      SizedBox(width: 1.w),
                      Text(
                        '${reel.reactionCount}',
                        style: GoogleFonts.poppins(
                          fontSize: 9.sp,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Play button
            Center(
              child: Container(
                padding: EdgeInsets.all(3.w),
                decoration: BoxDecoration(
                  color: Colors.black.withAlpha(153),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.amber,
                    width: 2,
                  ),
                ),
                child: Icon(
                  Icons.play_arrow_rounded,
                  color: Colors.amber,
                  size: 8.w,
                ),
              ),
            ),

            // Premium badge
            Positioned(
              top: 2.h,
              right: 2.w,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Colors.amber, Colors.orange],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.star, color: Colors.white, size: 12),
                    SizedBox(width: 1.w),
                    Text(
                      'Premium',
                      style: GoogleFonts.poppins(
                        fontSize: 8.sp,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildThumbnailPlaceholder() {
    return Container(
      color: Colors.grey[900],
      child: Center(
        child: Icon(
          Icons.video_library_rounded,
          size: 15.w,
          color: Colors.amber,
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      height: 30.h,
      margin: EdgeInsets.symmetric(horizontal: 4.w),
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Colors.white.withAlpha(13),
        border: Border.all(
          color: Colors.white.withAlpha(26),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.video_library_outlined,
            size: 15.w,
            color: Colors.white38,
          ),
          SizedBox(height: 2.h),
          Text(
            'No reels yet',
            style: GoogleFonts.poppins(
              fontSize: 14.sp,
              color: Colors.white70,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 1.h),
          Text(
            'Check back later for premium content',
            style: GoogleFonts.poppins(
              fontSize: 10.sp,
              color: Colors.white38,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
