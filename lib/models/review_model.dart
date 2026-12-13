class ReviewModel {
  final String id;
  final int meetupId;
  final String proofNumber;
  final int reviewerId;
  final String reviewerName;
  final String reviewerNim;
  final int targetUserId;
  final String targetUserName;
  final int rating;
  final String comment;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final bool isEdited;

  final bool? serverCanEdit;

  ReviewModel({
    required this.id,
    required this.meetupId,
    required this.proofNumber,
    required this.reviewerId,
    required this.reviewerName,
    required this.reviewerNim,
    required this.targetUserId,
    required this.targetUserName,
    required this.rating,
    required this.comment,
    required this.createdAt,
    this.updatedAt,
    this.isEdited = false,
    this.serverCanEdit,
  });

  factory ReviewModel.fromServer(
    Map<String, dynamic> json, {
    String proofNumber = '',
    String targetUserName = 'Mitra Transaksi',
  }) {
    int toInt(dynamic v) => v is int ? v : int.tryParse('${v ?? ''}') ?? 0;
    DateTime? toTime(dynamic v) => DateTime.tryParse('${v ?? ''}')?.toLocal();
    return ReviewModel(
      id: '${json['id']}',
      meetupId: toInt(json['meetup_id']),
      proofNumber: proofNumber,
      reviewerId: toInt(json['reviewer_id']),
      reviewerName: (json['reviewer_name'] ?? 'Mahasiswa Unand').toString(),
      reviewerNim: '',
      targetUserId: toInt(json['reviewee_id']),
      targetUserName: targetUserName,
      rating: toInt(json['rating']),
      comment: (json['comment'] ?? '').toString(),
      createdAt: toTime(json['created_at']) ?? DateTime.now(),
      updatedAt: toTime(json['updated_at']),
      isEdited: json['is_edited'] as bool? ?? false,
      serverCanEdit: json['can_edit'] as bool?,
    );
  }

  bool get canEdit {
    if (serverCanEdit != null) return serverCanEdit!;
    if (isEdited) return false;
    final diffDays = DateTime.now().difference(createdAt).inDays;
    return diffDays < 7;
  }

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      id: json['id'] as String,
      meetupId: json['meetup_id'] as int,
      proofNumber: json['proof_number'] as String,
      reviewerId: json['reviewer_id'] as int,
      reviewerName: json['reviewer_name'] as String,
      reviewerNim: json['reviewer_nim'] as String? ?? '',
      targetUserId: json['target_user_id'] as int,
      targetUserName: json['target_user_name'] as String? ?? 'Mitra Transaksi',
      rating: json['rating'] as int,
      comment: json['comment'] as String? ?? '',
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
      isEdited: json['is_edited'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'meetup_id': meetupId,
      'proof_number': proofNumber,
      'reviewer_id': reviewerId,
      'reviewer_name': reviewerName,
      'reviewer_nim': reviewerNim,
      'target_user_id': targetUserId,
      'target_user_name': targetUserName,
      'rating': rating,
      'comment': comment,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'is_edited': isEdited,
    };
  }

  ReviewModel copyWith({
    int? rating,
    String? comment,
    DateTime? updatedAt,
    bool? isEdited,
  }) {
    return ReviewModel(
      id: id,
      meetupId: meetupId,
      proofNumber: proofNumber,
      reviewerId: reviewerId,
      reviewerName: reviewerName,
      reviewerNim: reviewerNim,
      targetUserId: targetUserId,
      targetUserName: targetUserName,
      rating: rating ?? this.rating,
      comment: comment ?? this.comment,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isEdited: isEdited ?? this.isEdited,
      serverCanEdit: serverCanEdit,
    );
  }
}
