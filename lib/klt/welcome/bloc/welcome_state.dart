part of 'welcome_bloc.dart';

class KWelcomeState {
  WelcomeTest data;

  KWelcomeState({required this.data});

  factory KWelcomeState.initial() => KWelcomeState(data: WelcomeTest());

  KWelcomeState copyWith({WelcomeTest? data}) =>
      KWelcomeState(data: data ?? this.data);

  KWelcomeState setData({required WelcomeTest data}) => copyWith(data: data);
}
