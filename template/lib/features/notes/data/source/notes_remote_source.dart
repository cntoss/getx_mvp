import 'package:getx_mvp_template/core/constants/app_endpoints.dart';
import 'package:getx_mvp_template/core/network/dio_api_client.dart';
import 'package:getx_mvp_template/features/notes/data/model/note_model.dart';

/// HTTP calls for this feature. Returns parsed models or throws.
class NotesRemoteSource {
  NotesRemoteSource(this._client);

  final DioApiClient _client;

  static const String _base = AppEndpoints.notes;

  Future<List<NoteModel>> fetchNotes({
    required int page,
    required int limit,
  }) async {
    final data = await _client.get(
      _base,
      queryParams: {'page': page, 'limit': limit},
    );
    return (data as List<dynamic>)
        .map((json) => NoteModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<NoteModel> createNote(NoteModel record) async {
    final data = await _client.post(_base, body: record.toJson());
    return NoteModel.fromJson(data as Map<String, dynamic>);
  }

  Future<NoteModel> updateNote(NoteModel record) async {
    final id = record.id;
    final data = await _client.put('$_base/$id', body: record.toJson());
    return NoteModel.fromJson(data as Map<String, dynamic>);
  }

  Future<void> deleteNote(String id) async {
    await _client.delete('$_base/$id');
  }
}
