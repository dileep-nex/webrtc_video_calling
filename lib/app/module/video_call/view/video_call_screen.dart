// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:livekit_client/livekit_client.dart';
// import 'package:webrtc_video_calling/app/module/video_call/controller/video_calling_controller.dart';
//
// class VideoCallScreen extends GetView<VideoCallingController> {
//   const VideoCallScreen({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//
//     return Scaffold(
//       backgroundColor: Colors.black,
//       appBar: AppBar(
//         title: Text('Room: ${controller.roomName}'),
//         backgroundColor: Colors.black,
//         foregroundColor: Colors.white,
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back),
//           onPressed: controller.leaveRoom,
//         ),
//       ),
//       body: Obx(() => controller.isConnecting.value
//           ? _buildLoadingWidget()
//           : _buildVideoGrid(controller)),
//       bottomNavigationBar: _buildControls(controller),
//     );
//   }
//
//   Widget _buildLoadingWidget() {
//     return const Center(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           CircularProgressIndicator(),
//           SizedBox(height: 16),
//           Text(
//             'Connecting to room...',
//             style: TextStyle(color: Colors.white),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildVideoGrid(VideoCallingController controller) {
//     return Obx(() {
//       if (controller.participantTracks.isEmpty) {
//         return const Center(
//           child: Text(
//             'No participants in the room',
//             style: TextStyle(color: Colors.white),
//           ),
//         );
//       }
//
//       // Calculate grid layout
//       int participantCount = controller.participantTracks.length;
//       int crossAxisCount = participantCount == 1 ? 1 :
//       participantCount <= 4 ? 2 : 3;
//
//       return GridView.builder(
//         padding: const EdgeInsets.all(8),
//         gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//           crossAxisCount: crossAxisCount,
//           childAspectRatio: 0.75,
//           crossAxisSpacing: 8,
//           mainAxisSpacing: 8,
//         ),
//         itemCount: participantCount,
//         itemBuilder: (context, index) {
//           return _buildParticipantWidget(controller.participantTracks[index]);
//         },
//       );
//     });
//   }
//
//   Widget _buildParticipantWidget(ParticipantTrack track) {
//     return Container(
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(8),
//         border: track.participant.isSpeaking
//             ? Border.all(color: Colors.green, width: 2)
//             : null,
//       ),
//       child: ClipRRect(
//         borderRadius: BorderRadius.circular(8),
//         child: Stack(
//           children: [
//             // Video or placeholder
//             _buildVideoWidget(track),
//             // Participant info
//             Positioned(
//               bottom: 8,
//               left: 8,
//               right: 8,
//               child: Container(
//                 padding: const EdgeInsets.symmetric(
//                   horizontal: 8,
//                   vertical: 4,
//                 ),
//                 decoration: BoxDecoration(
//                   color: Colors.black54,
//                   borderRadius: BorderRadius.circular(4),
//                 ),
//                 child: Row(
//                   children: [
//                     Icon(
//                       track.hasAudio && !track.isAudioMuted
//                           ? Icons.mic
//                           : Icons.mic_off,
//                       color: track.hasAudio && !track.isAudioMuted
//                           ? Colors.white
//                           : Colors.red,
//                       size: 16,
//                     ),
//                     const SizedBox(width: 4),
//                     Expanded(
//                       child: Text(
//                         track.isLocal
//                             ? 'You'
//                             : (track.participant.name.isNotEmpty
//                             ? track.participant.name
//                             : track.participant.identity),
//                         style: const TextStyle(
//                           color: Colors.white,
//                           fontSize: 12,
//                         ),
//                         overflow: TextOverflow.ellipsis,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildVideoWidget(ParticipantTrack track) {
//     final videoTrack = track.videoTrack;
//     if (track.hasVideo && !track.isVideoMuted && videoTrack != null && videoTrack is VideoTrack) {
//       return VideoTrackRenderer(
//         videoTrack as VideoTrack,
//         renderMode: VideoRenderMode.auto,
//       );
//     } else {
//       return Container(
//         color: Colors.grey.shade800,
//         child: Center(
//           child: CircleAvatar(
//             radius: 30,
//             backgroundColor: Colors.blue,
//             child: Text(
//               track.isLocal
//                   ? 'You'[0].toUpperCase()
//                   : (track.participant.name.isNotEmpty
//                   ? track.participant.name[0].toUpperCase()
//                   : track.participant.identity[0].toUpperCase()),
//               style: const TextStyle(
//                 color: Colors.white,
//                 fontSize: 24,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//           ),
//         ),
//       );
//     }
//   }
//
//   Widget _buildControls(VideoCallingController controller) {
//     return Container(
//       color: Colors.black87,
//       padding: const EdgeInsets.symmetric(vertical: 16),
//       child: Obx(() => Row(
//         mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//         children: [
//           FloatingActionButton(
//             onPressed: controller.toggleMicrophone,
//             backgroundColor: controller.isMicEnabled.value ? Colors.white : Colors.red,
//             child: Icon(
//               controller.isMicEnabled.value ? Icons.mic : Icons.mic_off,
//               color: controller.isMicEnabled.value ? Colors.black : Colors.white,
//             ),
//           ),
//           FloatingActionButton(
//             onPressed: controller.toggleCamera,
//             backgroundColor: controller.isCameraEnabled.value ? Colors.white : Colors.red,
//             child: Icon(
//               controller.isCameraEnabled.value ? Icons.videocam : Icons.videocam_off,
//               color: controller.isCameraEnabled.value ? Colors.black : Colors.white,
//             ),
//           ),
//           FloatingActionButton(
//             onPressed: controller.leaveRoom,
//             backgroundColor: Colors.red,
//             child: const Icon(
//               Icons.call_end,
//               color: Colors.white,
//             ),
//           ),
//         ],
//       )),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:livekit_client/livekit_client.dart';
import 'package:webrtc_video_calling/app/module/video_call/controller/video_calling_controller.dart';

class VideoCallScreen extends GetView<VideoCallingController> {
  const VideoCallScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F23),
      extendBodyBehindAppBar: true,
      appBar: _buildAppBar(),
      body: Stack(
        children: [
          // Gradient background
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF0F0F23),
                  Color(0xFF1A1A3A),
                  Color(0xFF2D1B69),
                ],
              ),
            ),
          ),
          // Main content
          SafeArea(
            child: Obx(() => AnimatedSwitcher(
              duration: const Duration(milliseconds: 500),
              child: controller.isConnecting.value
                  ? _buildLoadingWidget()
                  : _buildVideoGrid(controller),
            )),
          ),
          // Floating controls
          Positioned(
            bottom: 30,
            left: 20,
            right: 20,
            child: _buildFloatingControls(controller),
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      elevation: 0,
      backgroundColor: Colors.transparent,
      flexibleSpace: ClipRRect(
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withOpacity(0.7),
                Colors.transparent,
              ],
            ),
          ),
        ),
      ),
      leading: Container(
        margin: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.3),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Colors.white.withOpacity(0.1),
            width: 1,
          ),
        ),
        child: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
          onPressed: controller.leaveRoom,
        ),
      ),
      title: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.3),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: Colors.white.withOpacity(0.1),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: Colors.green,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              controller.roomName,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
      centerTitle: true,
    );
  }

  Widget _buildLoadingWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [
                  Colors.purple.withOpacity(0.3),
                  Colors.blue.withOpacity(0.3),
                ],
              ),
            ),
            child: const Center(
              child: CircularProgressIndicator(
                strokeWidth: 3,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Connecting to room...',
            style: TextStyle(
              color: Colors.white.withOpacity(0.9),
              fontSize: 18,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Please wait while we establish connection',
            style: TextStyle(
              color: Colors.white.withOpacity(0.6),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVideoGrid(VideoCallingController controller) {
    return Obx(() {
      if (controller.participantTracks.isEmpty) {
        return _buildEmptyState();
      }

      int participantCount = controller.participantTracks.length;

      // Single participant - full screen
      if (participantCount == 1) {
        return _buildSingleParticipant(controller.participantTracks[0]);
      }

      // Multiple participants - grid layout
      int crossAxisCount = participantCount <= 4 ? 2 : 3;

      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
        child: GridView.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            childAspectRatio: 0.75,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemCount: participantCount,
          itemBuilder: (context, index) {
            return _buildParticipantWidget(controller.participantTracks[index]);
          },
        ),
      );
    });
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [
                  Colors.purple.withOpacity(0.2),
                  Colors.blue.withOpacity(0.2),
                ],
              ),
              border: Border.all(
                color: Colors.white.withOpacity(0.1),
                width: 2,
              ),
            ),
            child: Icon(
              Icons.people_outline,
              size: 50,
              color: Colors.white.withOpacity(0.7),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Waiting for participants',
            style: TextStyle(
              color: Colors.white.withOpacity(0.9),
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Share the room code with others to join',
            style: TextStyle(
              color: Colors.white.withOpacity(0.6),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSingleParticipant(ParticipantTrack track) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 120),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 20,
            spreadRadius: 5,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            _buildVideoWidget(track),
            _buildParticipantOverlay(track),
          ],
        ),
      ),
    );
  }

  Widget _buildParticipantWidget(ParticipantTrack track) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: track.participant.isSpeaking
                ? Colors.green.withOpacity(0.4)
                : Colors.black.withOpacity(0.2),
            blurRadius: track.participant.isSpeaking ? 15 : 10,
            spreadRadius: track.participant.isSpeaking ? 3 : 1,
          ),
        ],
        border: track.participant.isSpeaking
            ? Border.all(color: Colors.green, width: 2)
            : Border.all(color: Colors.white.withOpacity(0.1), width: 1),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            _buildVideoWidget(track),
            _buildParticipantOverlay(track),
          ],
        ),
      ),
    );
  }

  Widget _buildParticipantOverlay(ParticipantTrack track) {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [
              Colors.black.withOpacity(0.8),
              Colors.transparent,
            ],
          ),
        ),
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: track.hasAudio && !track.isAudioMuted
                    ? Colors.green.withOpacity(0.8)
                    : Colors.red.withOpacity(0.8),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                track.hasAudio && !track.isAudioMuted
                    ? Icons.mic
                    : Icons.mic_off,
                color: Colors.white,
                size: 16,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                track.isLocal
                    ? 'You'
                    : (track.participant.name.isNotEmpty
                    ? track.participant.name
                    : track.participant.identity),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVideoWidget(ParticipantTrack track) {
    final videoTrack = track.videoTrack;
    if (track.hasVideo && !track.isVideoMuted && videoTrack != null && videoTrack is VideoTrack) {
      return VideoTrackRenderer(
        videoTrack as VideoTrack,
        renderMode: VideoRenderMode.auto,
      );
    } else {
      return Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.purple.withOpacity(0.3),
              Colors.blue.withOpacity(0.3),
              Colors.indigo.withOpacity(0.3),
            ],
          ),
        ),
        child: Center(
          child: CircleAvatar(
            radius: 40,
            backgroundColor: Colors.white.withOpacity(0.1),
            child: Text(
              track.isLocal
                  ? 'You'[0].toUpperCase()
                  : (track.participant.name.isNotEmpty
                  ? track.participant.name[0].toUpperCase()
                  : track.participant.identity[0].toUpperCase()),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      );
    }
  }

  Widget _buildFloatingControls(VideoCallingController controller) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.black.withOpacity(0.8),
            Colors.grey.shade900.withOpacity(0.8),
          ],
        ),
        borderRadius: BorderRadius.circular(25),
        border: Border.all(
          color: Colors.white.withOpacity(0.1),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 20,
            spreadRadius: 5,
          ),
        ],
      ),
      child: Obx(() => Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildControlButton(
            icon: controller.isMicEnabled.value ? Icons.mic : Icons.mic_off,
            isEnabled: controller.isMicEnabled.value,
            onPressed: controller.toggleMicrophone,
            color: Colors.white,
          ),
          _buildControlButton(
            icon: controller.isCameraEnabled.value ? Icons.videocam : Icons.videocam_off,
            isEnabled: controller.isCameraEnabled.value,
            onPressed: controller.toggleCamera,
            color: Colors.white,
          ),
          _buildControlButton(
            icon: Icons.call_end,
            isEnabled: false,
            onPressed: controller.leaveRoom,
            color: Colors.red,
            isEndCall: true,
          ),
        ],
      )),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required bool isEnabled,
    required VoidCallback onPressed,
    required Color color,
    bool isEndCall = false,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 60,
      height: 60,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: isEndCall
            ? LinearGradient(
          colors: [Colors.red.shade600, Colors.red.shade800],
        )
            : isEnabled
            ? LinearGradient(
          colors: [Colors.white, Colors.grey.shade200],
        )
            : LinearGradient(
          colors: [Colors.red.shade600, Colors.red.shade800],
        ),
        boxShadow: [
          BoxShadow(
            color: isEndCall
                ? Colors.red.withOpacity(0.4)
                : isEnabled
                ? Colors.white.withOpacity(0.2)
                : Colors.red.withOpacity(0.4),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(30),
          onTap: onPressed,
          child: Icon(
            icon,
            color: isEndCall
                ? Colors.white
                : isEnabled
                ? Colors.black87
                : Colors.white,
            size: 28,
          ),
        ),
      ),
    );
  }
}