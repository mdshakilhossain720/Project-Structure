import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lms/features/message/models/message_model.dart';
import 'package:lms/services/local_storage_service.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;

import '../core/utils/global_function.dart';

class SocketService {
  static final SocketService _instance = SocketService._internal();

  factory SocketService() {
    return _instance;
  }

  SocketService._internal();

  io.Socket? socket;
  final StreamController<MessageModel> _newMessageStream =
      StreamController.broadcast();

  Stream<MessageModel> get newMessageStream => _newMessageStream.stream;

  void conntectToSocket() async {

    if (socket != null && socket!.connected) {
      GlobalFunction.logDebug('Socket is already connected.');
      return;
    }else{
      final int? userId =
      await LocalStorageService().getUser().then((value) => value.id);

      try {
        socket = io.io(
          'https://bridgelms.razinsoft.com:8100',
          io.OptionBuilder()
              .setTransports(['websocket']).setQuery({'userId': userId}).build(),
        );
        socket!.connect();
      } catch (e) {
        GlobalFunction.logDebug(e.toString());
      }
      socket!.on('connect', (_) {
        GlobalFunction.logDebug('Socket Connected');
      });

      socket!.on('new-message', (data) {
        GlobalFunction.logDebug('message data triggered: $data');
        try {
          final messageMap = Map<String, dynamic>.from(data);
          messageMap['created_at'] = DateTime.now().toIso8601String();

          // parse the messageMap to a MessageModel object
          final message = MessageModel.fromMap(messageMap);


          _newMessageStream.add(message);
        } catch (e) {
          GlobalFunction.logDebug('error: $e');
          rethrow;
        }
      });

      socket!.on('message-status-updated', (data) {
        GlobalFunction.logDebug('message-status-updated: $data');
      });

      socket!.on('error', (data) {
        GlobalFunction.logDebug('error: $data');
      });
    }


  }

  void sendMessage(MessageModel message) {
    if (socket != null && socket!.connected){
      socket!.emit('new-message', message);
    }

  }

  void disConnect() {
    if (socket != null && socket!.connected) {
      socket?.disconnect();
      socket?.destroy();
      GlobalFunction.logDebug('Socket Disconnected');
      socket = null;

    }
   /* *//*_newMessageStream.close();
    socket.dispose();*//*
    GlobalFunction.logDebug('Socket Disconnected');*/
  }
}
