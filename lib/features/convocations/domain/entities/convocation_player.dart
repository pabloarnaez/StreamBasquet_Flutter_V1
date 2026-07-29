import 'package:equatable/equatable.dart';

class ConvocationPlayer extends Equatable {
  const ConvocationPlayer({
    required this.membershipId,
    required this.playerId,
    required this.shirtNumber,
    this.isCaptain = false,
  });

  final String membershipId;
  final String playerId;
  final int? shirtNumber;
  final bool isCaptain;

  ConvocationPlayer copyWith({bool? isCaptain}) => ConvocationPlayer(
    membershipId: membershipId,
    playerId: playerId,
    shirtNumber: shirtNumber,
    isCaptain: isCaptain ?? this.isCaptain,
  );

  @override
  List<Object?> get props => [membershipId, playerId, shirtNumber, isCaptain];
}
