import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase;
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:vibebuy/core/errors/exceptions.dart';
import 'package:vibebuy/features/authentication/data/models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<UserModel> signUpWithEmailAndPassword(String email, String password, String username);

  Future<UserModel> signUpWithGoogle();

  Future<UserModel> signUpWithFacebook();

  Future<UserModel> signInWithEmailAndPassword(String email, String password);

  Future<UserModel> signInWithGoogle();

  Future<UserModel> signInWithFacebook();

  Future<String> sendOtp(String phoneNumber);

  Future<UserModel> signInWithOtp(String verificationId, String smsCode);

  Future<UserModel> signUpWithOtp(String verificationId, String smsCode, String username);

  Future<void> signOut();

  UserModel? getCurrentUser();

  Stream<User?> get authStateChanges;
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final FirebaseFirestore firestore;
  final FirebaseAuth firebaseAuth;
  final GoogleSignIn googleSignIn;
  final FacebookAuth facebookAuth;

  AuthRemoteDataSourceImpl( {
    required this.firebaseAuth,
    required this.googleSignIn,
    required this.facebookAuth,
    required this.firestore,
  });

  UserModel _userModelFromFirebaseUser(User user) {
    return UserModel(
      id: user.uid,
      email: user.email??'',
      username: user.displayName??'',
      photoUrl: user.photoURL, createdAt: '',
    );
  }

  @override
  // ignore: override_on_non_overriding_member
  Future<void> saveUserToFirestore(firebase.User user) async {
    final userRef = firestore.collection('users').doc(user.uid);
    final userModel = UserModel(
      id: user.uid, 
      email: user.email??'No email', 
      username: user.displayName ?? 'No name', createdAt: ''
      );
      await userRef.set(userModel.toMap(), SetOptions(merge: true));
  }

  @override
Future<UserModel> signUpWithEmailAndPassword(
    String email, String password, String username) async {
  try {
    // Create user with email and password
    final UserCredential userCredential = await firebaseAuth
        .createUserWithEmailAndPassword(email: email, password: password);

    final user = userCredential.user;

    if (user == null) {
      throw AuthException('User creation failed. Please try again.');
    }

    // Update display name after successful creation
    await user.updateDisplayName(username);

    // Save user to Firestore
    await saveUserToFirestore(user);

    // Reload user to ensure displayName is updated before returning
    await user.reload();
    final updatedUser = firebaseAuth.currentUser;

    return _userModelFromFirebaseUser(updatedUser!);
  } on FirebaseAuthException catch (e) {
    if (e.code == 'email-already-in-use') {
      throw AuthException('This email is already registered.');
    } else if (e.code == 'invalid-email') {
      throw AuthException('The email format is invalid.');
    } else if (e.code == 'weak-password') {
      throw AuthException('Password should be at least 6 characters.');
    } else {
      throw AuthException(e.message ?? 'An unknown Firebase error occurred.');
    }
  } catch (e) {
    throw AuthException('An unexpected error occurred: $e');
  }
}

  @override
  Future<UserModel> signUpWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await googleSignIn.signIn();
      if (googleUser == null) {
        throw const AuthException('Google Sign-In aborted by user.');
      }
      

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.idToken,
        idToken: googleAuth.idToken,
      );

      final UserCredential userCredential = await firebaseAuth.signInWithCredential(credential);
      return _userModelFromFirebaseUser(userCredential.user!);
      
    } on FirebaseAuthException catch (e) {
      throw AuthException(e.message ?? 'An unknown error occurred during Google sign up.');
    } catch (e) {
      throw AuthException('An unexpected error occurred: $e');
    }
  }

  @override
  Future<UserModel> signUpWithFacebook() async {
    try {
      final LoginResult result = await facebookAuth.login();
      

      if (result.status == LoginStatus.success) {
        final AccessToken accessToken = result.accessToken!;
        final AuthCredential credential = FacebookAuthProvider.credential(accessToken.token);
        final UserCredential userCredential = await firebaseAuth.signInWithCredential(credential);
        return _userModelFromFirebaseUser(userCredential.user!);
      } else if (result.status == LoginStatus.cancelled) {
        throw const AuthException('Facebook Sign-In cancelled by user.');
      } else {
        throw AuthException(result.message ?? 'An unknown error occurred during Facebook sign up.');
      }
    } on FirebaseAuthException catch (e) {
      throw AuthException(e.message ?? 'An unknown error occurred during Facebook sign up.');
    } catch (e) {
      throw AuthException('An unexpected error occurred: $e');
    }
  }

  @override
  Future<UserModel> signInWithEmailAndPassword(String email, String password) async {
    try {
      final UserCredential userCredential = await firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = userCredential.user!;

      await saveUserToFirestore(user);
      return _userModelFromFirebaseUser(userCredential.user!);
    } on FirebaseAuthException catch (e) {
      throw AuthException(e.message ?? 'An unknown error occurred during sign in.');
    } catch (e) {
      throw AuthException('An unexpected error occurred: $e');
    }
  }

  @override
  Future<UserModel> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await googleSignIn.signIn();
      if (googleUser == null) {
        throw const AuthException('Google Sign-In aborted by user.');
      }
      
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.idToken,
        idToken: googleAuth.idToken,
      );
      
      final UserCredential userCredential = await firebaseAuth.signInWithCredential(credential);
      final user = userCredential.user!;
      await saveUserToFirestore(user);
      return _userModelFromFirebaseUser(userCredential.user!);
    } on FirebaseAuthException catch (e) {
      throw AuthException(e.message ?? 'An unknown error occurred during Google sign in.');
    } catch (e) {
      throw AuthException('An unexpected error occurred: $e');
    }
  }

  @override
  Future<UserModel> signInWithFacebook() async {
    try {
      final LoginResult result = await facebookAuth.login();
      if (result.status == LoginStatus.success) {
        final AccessToken accessToken = result.accessToken!;
        final AuthCredential credential = FacebookAuthProvider.credential(accessToken.token);
        final UserCredential userCredential = await firebaseAuth.signInWithCredential(credential);
        final user = userCredential.user!;
        await saveUserToFirestore(user);
        return _userModelFromFirebaseUser(userCredential.user!);
      } else if (result.status == LoginStatus.cancelled) {
        throw const AuthException('Facebook Sign-In cancelled by user.');
      } else {
        throw AuthException(result.message ?? 'An unknown error occurred during Facebook sign in.');
      }
    } on FirebaseAuthException catch (e) {
      throw AuthException(e.message ?? 'An unknown error occurred during Facebook sign in.');
    } catch (e) {
      throw AuthException('An unexpected error occurred: $e');
    }
  }

  @override
  Future<String> sendOtp(String phoneNumber) async {
    final completer = Completer<String>();
    try {
      await firebaseAuth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        verificationCompleted: (PhoneAuthCredential credential) async {
          if (!completer.isCompleted) {
            completer.completeError(const AuthException('Auto verification completed. Please try manual sign-in if needed.'));
          }
        },
        verificationFailed: (FirebaseAuthException e) {
          if (!completer.isCompleted) {
            completer.completeError(AuthException(e.message ?? 'Phone verification failed.'));
          }
        },
        codeSent: (String verificationId, int? resendToken) {
          if (!completer.isCompleted) {
            completer.complete(verificationId);
          }
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          if (!completer.isCompleted) {
            completer.complete(verificationId);
          }
        },
      );
    } on FirebaseAuthException catch (e) {
      if (!completer.isCompleted) {
        completer.completeError(AuthException(e.message ?? 'An unknown error occurred during OTP send.'));
      }
    } catch (e) {
      if (!completer.isCompleted) {
        completer.completeError(AuthException('An unexpected error occurred: $e'));
      }
    }
    return completer.future;
  }

  @override
  Future<UserModel> signInWithOtp(String verificationId, String smsCode) async {
    try {
      final PhoneAuthCredential credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: smsCode,
      );
      
      final UserCredential userCredential = await firebaseAuth.signInWithCredential(credential);
      final user = userCredential.user!;
      await saveUserToFirestore(user);
      return _userModelFromFirebaseUser(userCredential.user!);
    } on FirebaseAuthException catch (e) {
      throw AuthException(e.message ?? 'An unknown error occurred during OTP sign in.');
    } catch (e) {
      throw AuthException('An unexpected error occurred: $e');
    }
  }

  @override
  Future<UserModel> signUpWithOtp(String verificationId, String smsCode, String username) async {
    try {
      final PhoneAuthCredential credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: smsCode,
      );
      final UserCredential userCredential = await firebaseAuth.signInWithCredential(credential);
      await userCredential.user?.updateDisplayName(username);
      return _userModelFromFirebaseUser(userCredential.user!);
    } on FirebaseAuthException catch (e) {
      throw AuthException(e.message ?? 'An unknown error occurred during OTP sign up.');
    } catch (e) {
      throw AuthException('An unexpected error occurred: $e');
    }
  }


  @override
  Future<void> signOut() async {
    try {
      await firebaseAuth.signOut();
      await googleSignIn.signOut(); // Also sign out from Google
      await facebookAuth.logOut(); // Also sign out from Facebook
    } on FirebaseAuthException catch (e) {
      throw AuthException(e.message ?? 'An unknown error occurred during sign out.');
    } catch (e) {
      throw AuthException('An unexpected error occurred: $e');
    }
  }

  @override
  UserModel? getCurrentUser() {
    final user = firebaseAuth.currentUser;
    return user != null ? _userModelFromFirebaseUser(user) : null;
  }

  @override
  Stream<User?> get authStateChanges => firebaseAuth.authStateChanges();
}