import 'package:socket_io_client/socket_io_client.dart' as socket_io;

import '../../../core/constants/env.dart';
import '../../../core/storage/secure_storage_service.dart';

/// One socket per chat-room screen — connects when the screen opens,
/// disconnects on dispose (see `ConversationScreen`'s cleanup). Reuses the
/// stored access token exactly as the Dio client does, sent on the
/// handshake (`auth`), not a header (sockets can't set custom headers).
Future<socket_io.Socket> connectChatSocket(SecureStorageService storage) async {
  final token = await storage.accessToken;
  final socket = socket_io.io(
    '${Env.chatApiBaseUrl}/chat',
    socket_io.OptionBuilder()
        .setTransports(['websocket'])
        .setAuth({'token': token ?? ''})
        .disableAutoConnect()
        .build(),
  );
  socket.connect();
  return socket;
}
