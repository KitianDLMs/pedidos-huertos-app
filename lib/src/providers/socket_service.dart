import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import 'package:pedidoshuertos/src/environment/environment.dart';
import 'package:pedidoshuertos/src/models/user.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;

enum ServerStatus {
  Online,
  Offline,
  Connecting
}

class SocketService with ChangeNotifier {

  static final SocketService _instance = SocketService._internal();

  factory SocketService() {
    return _instance;
  }

  SocketService._internal();

  ServerStatus _serverStatus = ServerStatus.Connecting;
  late IO.Socket _socket;

  ServerStatus get serverStatus => this._serverStatus;

  set serverStatus(ServerStatus status) {
    this._serverStatus = status;
  }

  IO.Socket get socket => this._socket;
  Function get emit => this._socket.emit;

  void connect() async {
    final storedUser = GetStorage().read('user');
    final user = User.fromJson(storedUser ?? {});
    this._socket = IO.io( Environment.socketUrl , {
      'transports': ['websocket'],
      'autoConnect': true,
      'extraHeaders': {
        'id': user.id
      }
    });

    this._socket.on('connect', (_) {
      this._serverStatus = ServerStatus.Online;
      notifyListeners();
    });
  }

  void disconnect() {
    this._socket.disconnect();
  }
}