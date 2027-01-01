import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api_client.dart';

/// Read helpers tolerant of the portal's JSON (nulls, missing keys).
String _s(dynamic v) => v == null ? '' : v.toString();

class Hearing {
  Hearing({required this.id, required this.atLocal, required this.lawyer, required this.court, required this.place, required this.clientNeeded, required this.clientAnswer});

  final String id;
  final String atLocal;
  final String lawyer;
  final String court;
  final String place;
  final bool clientNeeded;
  final String clientAnswer; // '', 'yes', 'no'

  bool get awaitingAnswer => clientNeeded && clientAnswer.isEmpty;

  factory Hearing.fromJson(Map<String, dynamic> j) => Hearing(
        id: _s(j['id']),
        atLocal: _s(j['at_local']),
        lawyer: _s(j['lawyer']),
        court: _s(j['court']),
        place: _s(j['place']),
        clientNeeded: j['client_needed'] == true,
        clientAnswer: _s(j['client_answer']),
      );
}

class CaseUpdate {
  CaseUpdate({required this.id, required this.at, required this.text});
  final String id;
  final String at;
  final String text;
  factory CaseUpdate.fromJson(Map<String, dynamic> j) =>
      CaseUpdate(id: _s(j['id']), at: _s(j['at']), text: _s(j['text'] ?? j['note']));
}

class DocMeta {
  DocMeta({required this.id, required this.side, required this.name, required this.at, required this.pages});
  final String id;
  final String side;
  final String name;
  final String at;
  final int pages;
  factory DocMeta.fromJson(Map<String, dynamic> j) => DocMeta(
        id: _s(j['id']),
        side: _s(j['side']),
        name: _s(j['name']),
        at: _s(j['at']),
        pages: (j['pages'] as List?)?.length ?? (j['pages'] is int ? j['pages'] as int : 0),
      );
}

/// A document the office asked the client to provide (client_request).
class CaseRequest {
  CaseRequest({required this.id, required this.title, required this.text, required this.due, required this.state});
  final String id;
  final String title;
  final String text;
  final String due;
  final String state;
  bool get isOpen => state == 'open';
  factory CaseRequest.fromJson(Map<String, dynamic> j) => CaseRequest(
        id: _s(j['id']),
        title: _s(j['title']),
        text: _s(j['text']),
        due: _s(j['due']),
        state: _s(j['state']),
      );
}

class Matter {
  Matter({required this.id, required this.kind, required this.stage, required this.state, required this.lead, required this.title, required this.unread, required this.openRequests, required this.hasNextHearing});

  final String id;
  final String kind;
  final String stage;
  final String state;
  final String lead;
  final String title;
  final int unread;
  final int openRequests;
  final bool hasNextHearing;

  bool get isOpen => state == 'open';

  factory Matter.fromJson(Map<String, dynamic> j) => Matter(
        id: _s(j['id']),
        kind: _s(j['kind']),
        stage: _s(j['stage']),
        state: _s(j['state']),
        lead: _s(j['lead']),
        title: _s(j['title']),
        unread: (j['unread'] as num?)?.toInt() ?? 0,
        openRequests: (j['wants'] as List?)?.length ?? 0,
        hasNextHearing: j['next'] != null,
      );
}

class MatterDetail {
  MatterDetail({required this.id, required this.title, required this.kind, required this.stage, required this.state, required this.lead, required this.court, required this.caseNumber, required this.opponents, required this.hearings, required this.updates, required this.documents, required this.requests});

  final String id;
  final String title;
  final String kind;
  final String stage;
  final String state;
  final String lead;
  final String court;
  final String caseNumber;
  final List<String> opponents;
  final List<Hearing> hearings;
  final List<CaseUpdate> updates;
  final List<DocMeta> documents;
  final List<CaseRequest> requests;

  bool get isOpen => state == 'open';

  static List<Map<String, dynamic>> _maps(dynamic v) =>
      ((v as List?) ?? const [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();

  factory MatterDetail.fromJson(Map<String, dynamic> j) => MatterDetail(
        id: _s(j['id']),
        title: _s(j['title']),
        kind: _s(j['kind']),
        stage: _s(j['stage']),
        state: _s(j['state']),
        lead: _s(j['lead']),
        court: _s(j['court']),
        caseNumber: _s(j['case_number']),
        opponents: ((j['opponents'] as List?) ?? const []).map(_s).toList(),
        hearings: _maps(j['hearings']).map(Hearing.fromJson).toList(),
        updates: _maps(j['updates']).map(CaseUpdate.fromJson).toList(),
        documents: _maps(j['documents']).map(DocMeta.fromJson).toList(),
        requests: _maps(j['wants'])
            .where((e) => _s(e['state']) == 'open')
            .map(CaseRequest.fromJson)
            .toList(),
      );
}

/// A request opened for upload: the draft document's existing page positions.
class RequestDetail {
  RequestDetail({required this.id, required this.title, required this.text, required this.due, required this.pages});
  final String id;
  final String title;
  final String text;
  final String due;
  final List<int> pages;
  factory RequestDetail.fromJson(Map<String, dynamic> j) => RequestDetail(
        id: _s(j['id']),
        title: _s(j['title']),
        text: _s(j['text']),
        due: _s(j['due']),
        pages: ((j['pages'] as List?) ?? const [])
            .map((e) => e is int ? e : int.tryParse(_s(e)) ?? 0)
            .toList(),
      );
}

class Message {
  Message({required this.id, required this.side, required this.author, required this.at, required this.text});
  final String id;
  final String side;
  final String author;
  final String at;
  final String text;
  bool get fromClient => side == 'client';
  factory Message.fromJson(Map<String, dynamic> j) => Message(
        id: _s(j['id']),
        side: _s(j['side']),
        author: _s(j['author']),
        at: _s(j['at']),
        text: _s(j['text']),
      );
}

class Thread {
  Thread({required this.title, required this.open, required this.messages});
  final String title;
  final bool open;
  final List<Message> messages;
}

class DocPage {
  DocPage(this.bytes, this.mime);
  final Uint8List bytes;
  final String mime;
  bool get isImage => mime.startsWith('image/');
}

class MattersRepository {
  MattersRepository(this._dio);
  final Dio _dio;

  Future<List<Matter>> list() async {
    final res = await _dio.get<List<dynamic>>('matters');
    return (res.data ?? const [])
        .map((e) => Matter.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<MatterDetail> detail(String id) async {
    final res = await _dio.get<Map<String, dynamic>>('matters/$id');
    return MatterDetail.fromJson(res.data ?? const {});
  }

  Future<Thread> messages(String id) async {
    final res = await _dio.get<Map<String, dynamic>>('matters/$id/messages');
    final data = res.data ?? const {};
    final list = (data['messages'] as List?) ?? const [];
    return Thread(
      title: _s(data['title']),
      open: data['open'] == true,
      messages: list
          .map((e) => Message.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
    );
  }

  Future<void> send(String id, String text) async {
    await _dio.post('matters/$id/messages', data: {'text': text});
  }

  // ---- documents ----
  Future<DocPage> page(String docId, int position) async {
    final res = await _dio.get<List<int>>(
      'documents/$docId/$position',
      options: Options(responseType: ResponseType.bytes),
    );
    final mime = res.headers.value('content-type') ?? '';
    return DocPage(Uint8List.fromList(res.data ?? const []), mime);
  }

  // ---- requests (client uploads) ----
  Future<RequestDetail> request(String rid) async {
    final res = await _dio.get<Map<String, dynamic>>('requests/$rid');
    return RequestDetail.fromJson(res.data ?? const {});
  }

  Future<void> uploadPage(String rid, Uint8List bytes, String mime) async {
    await _dio.put(
      'requests/$rid/pages',
      data: bytes,
      options: Options(contentType: mime),
    );
  }

  Future<void> deletePage(String rid, int position) async {
    await _dio.delete('requests/$rid/pages/$position');
  }

  Future<void> sendRequest(String rid) async {
    await _dio.post('requests/$rid/send');
  }

  Future<void> cannotRequest(String rid, String text) async {
    await _dio.post('requests/$rid/cannot', data: {'text': text});
  }

  // ---- hearings ----
  Future<void> answerHearing(String hid, bool attend, String text) async {
    await _dio.post('hearings/$hid/answer',
        data: {'answer': attend ? 'yes' : 'no', 'text': text});
  }
}

final mattersRepositoryProvider =
    Provider<MattersRepository>((ref) => MattersRepository(ref.watch(dioProvider)));
