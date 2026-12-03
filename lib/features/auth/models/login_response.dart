// ignore_for_file: public_member_api_docs, sort_constructors_first

class LoginResponse {
  String? errorCode;
  String? statusCode;
  String? status;
  String? message;
  String? description;
  Data? data;

  LoginResponse({
    this.errorCode,
    this.statusCode,
    this.status,
    this.message,
    this.description,
    this.data,
  });

  LoginResponse.fromJson(Map<String, dynamic> json) {
    errorCode = json['error_code'];
    statusCode = json['status_code'];
    status = json['status'];
    message = json['message'];
    description = json['description'];
    data = json['data'] != null ? Data.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    data['error_code'] = errorCode;
    data['status_code'] = statusCode;
    data['status'] = status;
    data['message'] = message;
    data['description'] = description;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

// Data
class Data {
  bool? forcePasswordChange;
  String? fullName;
  String? userName;
  String? defaultModule;
  String? dateFormat;
  String? jwtToken;
  SessionStatus? sessionStatus;

  Data({
    this.forcePasswordChange,
    this.fullName,
    this.userName,
    this.defaultModule,
    this.dateFormat,
    this.jwtToken,
    this.sessionStatus,
  });

  Data.fromJson(Map<String, dynamic> json) {
    forcePasswordChange = json['force_password_change'];
    fullName = json['full_name'];
    userName = json['user_name'];
    defaultModule = json['default_module'];
    dateFormat = json['date_format'];
    jwtToken = json['jwt_token'];
    sessionStatus = json['session_status'] != null
        ? SessionStatus.fromJson(json['session_status'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    data['full_name'] = fullName;
    data['user_name'] = userName;
    data['default_module'] = defaultModule;
    data['date_format'] = dateFormat;
    data['jwt_token'] = jwtToken;
    if (sessionStatus != null) {
      data['session_status'] = sessionStatus!.toJson();
    }
    return data;
  }
}

// SessionStatus
class SessionStatus {
  bool? continueRequest;

  SessionStatus({this.continueRequest});

  SessionStatus.fromJson(Map<String, dynamic> json) {
    continueRequest = json['continue_request'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['continue_request'] = continueRequest;
    return data;
  }
}
