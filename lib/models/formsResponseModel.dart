import 'dart:collection';

class FormsResponseModel {
  bool? success;
  String? message;
  Data? data;

  FormsResponseModel({this.success, this.message, this.data});

  FormsResponseModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    message = json['message'];
    data = json['data'] != null ? Data.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    data['success'] = this.success;
    data['message'] = this.message;
    if (this.data != null) data['data'] = this.data!.toJson();
    return data;
  }
}

class Data {
  int? id;
  String? uuid;
  String? title;
  String? description;
  int? createdBy;

  /// FIX: was List<String>? + .cast<String>() → throws
  /// "List<dynamic> is not a subtype of String" at runtime.
  List<dynamic>? submissionType;

  bool? isActive;
  bool? isLive;
  bool? isTemplate;
  int? noOfCount;
  int? filledCount;
  List<Submissions>? submissions;

  Data({
    this.id,
    this.uuid,
    this.title,
    this.description,
    this.createdBy,
    this.submissionType,
    this.isActive,
    this.isLive,
    this.isTemplate,
    this.noOfCount,
    this.filledCount,
    this.submissions,
  });

  Data.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    uuid = json['uuid'];
    title = json['title']?.toString();
    description = json['description']?.toString();
    createdBy = json['createdBy'];

    // Safe parse — API returns List<dynamic>, not List<String>
    final raw = json['submissionType'];
    submissionType = raw is List
        ? raw.map((e) => e?.toString() ?? '').toList()
        : null;

    isActive = json['isActive'];
    isLive = json['isLive'];
    isTemplate = json['isTemplate'];
    noOfCount = json['noOfCount'];
    filledCount = json['filledCount'];

    if (json['submissions'] != null) {
      submissions = <Submissions>[];
      for (final v in (json['submissions'] as List)) {
        submissions!.add(Submissions.fromJson(v));
      }
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    data['id'] = id;
    data['uuid'] = uuid;
    data['title'] = title;
    data['description'] = description;
    data['createdBy'] = createdBy;
    data['submissionType'] = submissionType;
    data['isActive'] = isActive;
    data['isLive'] = isLive;
    data['isTemplate'] = isTemplate;
    data['noOfCount'] = noOfCount;
    data['filledCount'] = filledCount;
    if (submissions != null) {
      data['submissions'] = submissions!.map((v) => v.toJson()).toList();
    }
    return data;
  }

  /// Converts this model into the map shape [AnalyticsScreen] expects.
  ///
  /// Key differences vs the old Firestore approach:
  ///  • This API has no sections/pages. Questions are derived by scanning
  ///    all answers across all submissions (using questionId as unique key).
  ///  • `questionStats` is pre-built here and injected directly so the
  ///    screen doesn't need to walk sections→pages→questions.
  ///  • `submissions` (typed List<Submissions>) is passed through for the
  ///    export code which needs .isGuest / .submittedAtDate / .answerItems.
  Map<String, dynamic> toAnalyticsMap() {
    final subs = submissions ?? [];

    // ── Step 1: collect unique questions preserving first-seen order ──────────
    final Map<int, _QMeta> questionMeta = LinkedHashMap<int, _QMeta>();
    for (final sub in subs) {
      for (final ans in sub.answers ?? []) {
        final qId = ans.questionId ?? -1;
        if (!questionMeta.containsKey(qId)) {
          questionMeta[qId] = _QMeta(
            id: qId,
            label: ans.question ?? 'Question',
            type: (ans.type ?? 'text').toLowerCase(),
          );
        }
      }
    }

    // ── Step 2: collect all answer strings per questionId ─────────────────────
    final Map<int, List<String>> answersMap = {};
    for (final sub in subs) {
      for (final ans in sub.answers ?? []) {
        final qId = ans.questionId ?? -1;
        final val = ans.answer?.toString() ?? '';
        if (val.isNotEmpty) {
          answersMap.putIfAbsent(qId, () => []).add(val);
        }
      }
    }

    // ── Step 3: build questionStats list (consumed by AnalyticsScreen) ────────
    final List<Map<String, dynamic>> questionStats = [];
    for (final meta in questionMeta.values) {
      final answers = answersMap[meta.id] ?? [];
      final freq = <String, int>{};
      for (final a in answers) {
        freq[a] = (freq[a] ?? 0) + 1;
      }
      questionStats.add({
        'id': meta.id,
        'label': meta.label,
        'type': meta.type,         // 'radio' | 'checkbox' | 'rating' | 'dropdown' | 'text' …
        'answers': answers,        // List<String> of all responses
        'frequency': freq,         // Map<String,int> answer→count
        'responseRate': subs.isNotEmpty ? answers.length / subs.length : 0.0,
      });
    }

    // ── Step 4: filledForms for Submissions tab display ───────────────────────
    final List<Map<String, dynamic>> filledForms = subs.map((s) {
      return {
        'userId': s.submittedBy ?? 'unknown',
        'username': s.submittedBy ?? '',
        'submittedAt': s.submittedAt ?? '',
        'latitude': s.latitude ?? '',
        'longitude': s.longitude ?? '',
        'answers': (s.answers ?? []).map((a) => {
          'questionId': a.questionId,
          'questionText': a.question ?? '',
          'label': a.question ?? '',
          'type': a.type ?? 'text',
          'answerId': a.answerId,
          'answer': a.answer ?? '',
        }).toList(),
      };
    }).toList();

    return {
      'title': title ?? 'Untitled Form',
      'noOfCount': noOfCount,
      'isActive': isActive ?? false,
      'isLive': isLive ?? false,
      'isPublished': isTemplate ?? false,
      // Pre-built question stats — AnalyticsScreen reads this directly
      'questionStats': questionStats,
      // Empty sections — keeps _HorizBarChart from crashing
      'sections': <Map<String, dynamic>>[],
      'filledForms': filledForms,
      // Typed submissions list — used by export code
      'submissions': subs,
    };
  }
}

// Internal helper
class _QMeta {
  final int id;
  final String label;
  final String type;
  _QMeta({required this.id, required this.label, required this.type});
}

// ─────────────────────────────────────────────────────────────────────────────

class Submissions {
  String? submittedBy;
  String? submittedAt;
  String? latitude;
  String? longitude;
  List<Answers>? answers;

  Submissions({
    this.submittedBy,
    this.submittedAt,
    this.latitude,
    this.longitude,
    this.answers,
  });

  Submissions.fromJson(Map<String, dynamic> json) {
    submittedBy = json['submittedBy']?.toString();
    submittedAt = json['submittedAt']?.toString();
    latitude = json['latitude']?.toString();
    longitude = json['longitude']?.toString();
    if (json['answers'] != null) {
      answers = <Answers>[];
      for (final v in (json['answers'] as List)) {
        answers!.add(Answers.fromJson(v));
      }
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    data['submittedBy'] = submittedBy;
    data['submittedAt'] = submittedAt;
    data['latitude'] = latitude;
    data['longitude'] = longitude;
    if (answers != null) data['answers'] = answers!.map((v) => v.toJson()).toList();
    return data;
  }

  // ── Helpers used by the export code ──────────────────────────────────────

  /// True when this is a guest/live submission (no real user identity).
  bool get isGuest {
    final by = (submittedBy ?? '').toLowerCase().trim();
    return by.isEmpty || by == 'unknown';
  }

  /// Parsed DateTime from the ISO-8601 submittedAt string.
  DateTime? get submittedAtDate => submittedAt != null
      ? DateTime.tryParse(submittedAt!)
      : null;
}

// ─────────────────────────────────────────────────────────────────────────────

class Answers {
  int? questionId;
  String? question;
  String? type;
  int? answerId;
  String? answer;

  Answers({this.questionId, this.question, this.type, this.answerId, this.answer});

  Answers.fromJson(Map<String, dynamic> json) {
    questionId = json['questionId'];
    question = json['question']?.toString();
    type = json['type']?.toString();
    answerId = json['answerId'];
    // answer can be any JSON type — safely stringify
    final raw = json['answer'];
    answer = raw == null ? null : raw.toString();
  }

  Map<String, dynamic> toJson() => {
    'questionId': questionId,
    'question': question,
    'type': type,
    'answerId': answerId,
    'answer': answer,
  };

  // ── Helpers used by the export code ──────────────────────────────────────

  /// True when this answer supports multiple selections (checkbox).
  bool get isMultiSelect {
    final t = (type ?? '').toLowerCase();
    return t == 'checkbox' || t == 'multi_select' || t == 'multiselect';
  }

  /// For multi-select: individual items split by comma.
  /// For single answer: one-element list.
  List<String> get answerItems {
    if (answer == null || answer!.isEmpty) return [];
    if (isMultiSelect) {
      return answer!
          .split(',')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();
    }
    return [answer!];
  }
}