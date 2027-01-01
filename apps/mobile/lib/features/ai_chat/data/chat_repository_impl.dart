import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../core/error/failure.dart';
import '../../../core/logger/app_logger.dart';
import '../../../core/network/dio_client.dart';
import '../domain/assistant_destination.dart';
import '../domain/chat_message.dart';
import '../domain/chat_repository.dart';
import 'ask_response_dto.dart';
import 'history_item_dto.dart';
import 'on_device_assistant.dart';

final chatRepositoryProvider = Provider<ChatRepository>(
  (ref) => ChatRepositoryImpl(
    ref.watch(dioProvider),
    ref.watch(onDeviceAssistantProvider),
  ),
);

class ChatRepositoryImpl implements ChatRepository {
  ChatRepositoryImpl(
    this._dio,
    this._onDevice, [
    FlutterSecureStorage? historyStorage,
  ]) : _historyStorage = historyStorage ?? const FlutterSecureStorage();

  final Dio _dio;
  final OnDeviceAssistant _onDevice;
  final FlutterSecureStorage _historyStorage;
  int _localIds = 0;

  static const _historyCacheKey = 'offline_cached_ai_chat_history';

  String _nextId() => 'r${++_localIds}';

  @override
  Future<ChatMessage> send(ChatRequest request) async {
    final isBn = request.languageCode == 'bn';
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/ask',
        data: {
          'question': request.text,
          'lang': request.languageCode,
          'tz_offset_minutes': request.tzOffsetMinutes,
          if (request.elderlyId != null) 'elderly_id': request.elderlyId,
          if (request.imageBase64 != null) 'image_data': request.imageBase64,
        },
      );
      final data = response.data;
      if (data == null) throw const BadResponseFailure();
      final reply = AskResponseDto.fromJson(data).toMessage(id: _nextId());
      if (reply.text.isEmpty) throw const BadResponseFailure();
      // Alarms for what the server just saved; a failure here must not hide the answer.
      try {
        await _onDevice.applyServerActions(
          data,
          isBn: isBn,
          scheduleOnDevice: request.scheduleOnDevice,
        );
      } catch (error, stack) {
        AppLogger.error(
          'Scheduling the assistant action on the phone failed',
          error,
          stack,
        );
      }
      return reply;
    } on DioException catch (error) {
      final failure = Failure.from(error);
      // No connection or a failing server: the on-phone assistant still answers
      // the person (time, greetings, cached medicines and contacts, SOS help).
      if (failure.isConnectivity || failure is ServerFailure) {
        return _offlineAnswer(
          request.text,
          isBn: isBn,
          imageBase64: request.imageBase64,
        );
      }
      throw failure;
    } on Failure {
      rethrow;
    } catch (error, stack) {
      AppLogger.error('Reading the assistant answer failed', error, stack);
      throw const BadResponseFailure();
    }
  }

  Future<ChatMessage> _offlineAnswer(
    String text, {
    required bool isBn,
    String? imageBase64,
  }) async {
    final result = await _onDevice.answerOffline(
      text,
      isBn: isBn,
      imageBase64: imageBase64,
    );
    final contacts = result['contacts'];
    final action = result['action_taken']?.toString();
    return ChatMessage(
      id: _nextId(),
      author: ChatAuthor.assistant,
      text: '${result['answer'] ?? ''}'.trim(),
      answeredOffline: true,
      actionTaken: action,
      destination: action == 'navigate'
          ? AssistantDestination.fromServer(result['navigate_to']?.toString())
          : null,
      contacts: [
        if (contacts is List)
          for (final c in contacts)
            if (c is Map && '${c['phone'] ?? ''}'.trim().isNotEmpty)
              CareContact(
                name: '${c['name'] ?? c['phone']}',
                phone: '${c['phone']}',
              ),
      ],
    );
  }

  Future<void> _cacheHistoryRows(List<dynamic> rows) async {
    try {
      await _historyStorage.write(
        key: _historyCacheKey,
        value: jsonEncode(rows),
      );
    } catch (_) {}
  }

  Future<List<ChatMessage>?> _readCachedHistory() async {
    try {
      final raw = await _historyStorage.read(key: _historyCacheKey);
      if (raw == null) return null;
      final rows = jsonDecode(raw);
      if (rows is! List) return null;
      return [
        for (final row in rows)
          if (row is Map<String, dynamic>)
            ...HistoryItemDto.fromJson(row).toMessages(),
      ];
    } catch (_) {
      return null;
    }
  }

  @override
  Future<HistoryPage> history({
    int? beforeId,
    String query = '',
    int limit = 20,
  }) async {
    try {
      final response = await _dio.get<List<dynamic>>(
        '/ask/history',
        queryParameters: {
          'limit': limit,
          if (beforeId != null) 'before': beforeId,
          if (query.trim().isNotEmpty) 'q': query.trim(),
        },
      );
      final rows = response.data ?? const [];
      if (beforeId == null && query.trim().isEmpty) {
        await _cacheHistoryRows(rows);
      }
      final messages = [
        for (final row in rows)
          if (row is Map<String, dynamic>)
            ...HistoryItemDto.fromJson(row).toMessages(),
      ];
      return HistoryPage(messages: messages, hasMore: rows.length >= limit);
    } on DioException catch (error) {
      final failure = Failure.from(error);
      if (beforeId == null &&
          query.trim().isEmpty &&
          (failure.isConnectivity || failure is ServerFailure)) {
        final cached = await _readCachedHistory();
        if (cached != null) {
          return HistoryPage(messages: cached, hasMore: false);
        }
      }
      throw failure;
    } catch (error, stack) {
      AppLogger.error('Reading chat history failed', error, stack);
      throw const BadResponseFailure();
    }
  }

  @override
  Future<void> clearHistory() async {
    try {
      await _dio.delete<Object?>('/ask/history');
      try {
        await _historyStorage.delete(key: _historyCacheKey);
      } catch (_) {}
    } on DioException catch (error) {
      throw Failure.from(error);
    }
  }

  @override
  Future<String?> memoryPhoto(int memoryId) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/memories/$memoryId',
      );
      final image = response.data?['image_data']?.toString().trim();
      return image == null || image.isEmpty ? null : image;
    } on DioException catch (error) {
      throw Failure.from(error);
    }
  }
}
