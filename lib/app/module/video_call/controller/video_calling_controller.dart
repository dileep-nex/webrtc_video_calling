
import 'package:get/get.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:livekit_client/livekit_client.dart';
import '../../../../services/api_service.dart';
import '../../../../services/firebase_service.dart';
import '../../auth/controller/auth_controller.dart';

class VideoCallingController extends GetxController {
  final FirebaseService _firebaseService = FirebaseService.instance;
  final AuthController authController = Get.find<AuthController>();
  Room? _room;
  bool isNeedToDelete = false;
  EventsListener<RoomEvent>? _listener;

  // Reactive variables
  final RxList<ParticipantTrack> participantTracks = <ParticipantTrack>[].obs;
  final RxBool isConnecting = false.obs;
  final RxBool isCameraEnabled = true.obs;
  final RxBool isMicEnabled = true.obs;

  // Here is keys and api
  String apiSecret = "myapp_devkey";
  String apiKey = "supersecret_dev_123!@#";
  String serverUrl = "wss://livekit.nexever.org";


  // Room parameters
  String roomName = '';
  String roomCreator = '';

  @override
  void onInit() {
    super.onInit();
    // Get parameters from Get.arguments if passed
    if (Get.arguments != null) {
      roomName = Get.arguments['roomName'] ?? '';
      roomCreator = Get.arguments['roomCreator'] ?? '';
    }

    connectToRoom(roomName: roomName);
  }

  Future<String> generateToken() async {
    final api = ApiService();
    String tokenNew = '';

    try {
      final data = await api.getLivekitToken(
        room: roomName,
        user: roomCreator,
      );
      if (data != null && data["token"] != null) {
        tokenNew = data["token"];
        print("This is token: $tokenNew");
      } else {
        print("No token found in response");
      }
    } catch (e) {
      print("Error: $e");
    }

    return tokenNew;
  }


  Future<void> connectToRoom({required String roomName}) async {
    String token = await generateToken();
    print("Here is token::: ${token}");
    isConnecting.value = true;

    try {
      _room = Room();
      _listener = _room!.createListener();
      _setupListeners();
      print("Here is creator name: ${roomCreator}");
      if(roomCreator !=''){
         await updateOnFirebase( room: _room);
      }


      await _room!.connect(
        serverUrl,
        token,
        roomOptions: const RoomOptions(
          adaptiveStream: true,
          dynacast: true,
        ),
        fastConnectOptions: FastConnectOptions(
          microphone: const TrackOption(enabled: true),
          camera: const TrackOption(enabled: true),
        ),
      );
      await _room!.localParticipant?.setMicrophoneEnabled(true);
      await _room!.localParticipant?.setCameraEnabled(true);

      isConnecting.value = false;

    } catch (e) {
      print('Failed to connect: $e');
      isConnecting.value = false;
      showErrorDialog('Failed to connect to room: $e');
    }
  }

  void _setupListeners() {
    _listener
      ?..on<RoomDisconnectedEvent>((event) {
        _firebaseService.deleteCallHistory(roomName);
        print("Check listener: RoomDisconnectedEvent: ${event.reason}");

        Get.back();
      })
      ..on<ParticipantConnectedEvent>((event) {
        print("Check listener: ParticipantConnectedEvent: ${event.participant}");
        updateParticipants();
      })
      ..on<ParticipantDisconnectedEvent>((event) {
        print("Check listener: ParticipantDisconnectedEvent: ${event.participant}");
        updateParticipants();
      })
      ..on<TrackPublishedEvent>((event) {
        print("Check listener: TrackPublishedEvent: ${event.participant}");
        updateParticipants();
      })
      ..on<TrackUnpublishedEvent>((event) {
        print("Check listener: TrackUnpublishedEvent: ${event.participant}");
        updateParticipants();
      })
      ..on<TrackSubscribedEvent>((event) {
        print("Check listener: TrackSubscribedEvent: ${event.track}");
        updateParticipants();
      })
      ..on<TrackUnsubscribedEvent>((event) {
        print("Check listener: TrackUnsubscribedEvent: ${event.track}");
        updateParticipants();
      });

    _room?.addListener(updateParticipants);
  }

  void updateParticipants() {
    List<ParticipantTrack> tracks = [];

    // Add local participant
    if (_room?.localParticipant != null) {
      tracks.add(ParticipantTrack(
        participant: _room!.localParticipant!,
        isLocal: true,
      ));
    }

    // Add remote participants
    if (_room != null) {
      for (var participant in _room!.remoteParticipants.values) {
        tracks.add(ParticipantTrack(
          participant: participant,
          isLocal: false,
        ));
      }
    }
    participantTracks.value = tracks;

  }

  Future<void> updateOnFirebase({required Room? room}) async {
   await _firebaseService.saveCallHistory(
        roomName: roomName,
        roomId: roomName,
        participantName: '',
        startTime: DateTime.now(),
        endTime: DateTime.now(),
        duration: 2,
        );
  }



  void toggleCamera() async {
    if (_room?.localParticipant != null) {
      isCameraEnabled.value = !isCameraEnabled.value;
      await _room!.localParticipant!.setCameraEnabled(isCameraEnabled.value);
    }
  }

  void toggleMicrophone() async {
    if (_room?.localParticipant != null) {
      isMicEnabled.value = !isMicEnabled.value;
      await _room!.localParticipant!.setMicrophoneEnabled(isMicEnabled.value);
    }
  }

  void leaveRoom() async {
    await _room?.disconnect();
    await _room?.dispose();
    await _listener?.dispose();
    Get.back();
  }

  void showErrorDialog(String message) {
    Get.dialog(
      AlertDialog(
        title: const Text('Error'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Get.back(); // Close dialog
              Get.back(); // Close screen
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  void onClose() {
    _room?.removeListener(updateParticipants);
    _room?.disconnect();
    _room?.dispose();
    _listener?.dispose();
    super.onClose();
  }
}

class ParticipantTrack {
  final Participant participant;
  final bool isLocal;

  ParticipantTrack({
    required this.participant,
    required this.isLocal,
  });

  bool get hasVideo {
    return participant.videoTrackPublications.isNotEmpty;
  }

  bool get hasAudio {
    return participant.audioTrackPublications.isNotEmpty;
  }

  bool get isVideoMuted {
    final videoTrack = participant.videoTrackPublications.isNotEmpty
        ? participant.videoTrackPublications.first
        : null;
    return videoTrack?.muted ?? true;
  }

  bool get isAudioMuted {
    final audioTrack = participant.audioTrackPublications.isNotEmpty
        ? participant.audioTrackPublications.first
        : null;
    return audioTrack?.muted ?? true;
  }

  VideoTrack? get videoTrack {
    final videoPublication = participant.videoTrackPublications.isNotEmpty
        ? participant.videoTrackPublications.first
        : null;
    final track = videoPublication?.track;
    return (track is VideoTrack) ? track : null;
  }
}