import 'package:cloud_firestore/cloud_firestore.dart';

class UserProfile {
  final String uid;
  final String? email;
  final String? name;
  final String? deviceId;
  final bool isVip;
  final DateTime? vipExpireTime;
  final int inviteCount;
  final String? invitedBy;
  final String? loginType;
  final String? country;
  final DateTime? lastLoginTime;
  final DateTime? createdAt;

  UserProfile({
    required this.uid,
    this.email,
    this.name,
    this.deviceId,
    this.isVip = false,
    this.vipExpireTime,
    this.inviteCount = 0,
    this.invitedBy,
    this.loginType,
    this.country,
    this.lastLoginTime,
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'name': name,
      'device_id': deviceId,
      'is_vip': isVip,
      'vip_expire_time': vipExpireTime?.millisecondsSinceEpoch,
      'invite_count': inviteCount,
      'invited_by': invitedBy,
      'login_type': loginType,
      'country': country,
      'last_login_time': lastLoginTime?.millisecondsSinceEpoch,
      'created_at': createdAt?.millisecondsSinceEpoch,
    };
  }

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      uid: map['uid'] ?? '',
      email: map['email'],
      name: map['name'],
      deviceId: map['device_id'],
      isVip: map['is_vip'] ?? false,
      vipExpireTime: map['vip_expire_time'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['vip_expire_time'])
          : null,
      inviteCount: map['invite_count'] ?? 0,
      invitedBy: map['invited_by'],
      loginType: map['login_type'],
      country: map['country'],
      lastLoginTime: _parseTimestamp(map['last_login_time']),
      createdAt: _parseTimestamp(map['created_at']),
    );
  }

  static DateTime? _parseTimestamp(dynamic value) {
    if (value == null) return null;
    if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
    if (value is Timestamp) return value.toDate();
    return null;
  }

  UserProfile copyWith({
    String? email,
    String? name,
    String? deviceId,
    bool? isVip,
    DateTime? vipExpireTime,
    int? inviteCount,
    String? invitedBy,
    String? loginType,
    String? country,
    DateTime? lastLoginTime,
    DateTime? createdAt,
  }) {
    return UserProfile(
      uid: uid,
      email: email ?? this.email,
      name: name ?? this.name,
      deviceId: deviceId ?? this.deviceId,
      isVip: isVip ?? this.isVip,
      vipExpireTime: vipExpireTime ?? this.vipExpireTime,
      inviteCount: inviteCount ?? this.inviteCount,
      invitedBy: invitedBy ?? this.invitedBy,
      loginType: loginType ?? this.loginType,
      country: country ?? this.country,
      lastLoginTime: lastLoginTime ?? this.lastLoginTime,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
