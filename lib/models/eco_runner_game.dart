class EcoRunnerGame {
  final String instruction;
  final String background;
  final double speed;
  final double jumpForce;
  final int maxDuration;
  final List<RunnerObstacle> obstacles;
  final List<RunnerCollectible> collectibles;

  EcoRunnerGame({
    required this.instruction,
    required this.background,
    required this.speed,
    required this.jumpForce,
    required this.maxDuration,
    required this.obstacles,
    required this.collectibles,
  });
}

class RunnerObstacle {
  final String type;
  RunnerObstacle({required this.type});
}

class RunnerCollectible {
  final String type;
  RunnerCollectible({required this.type});
}
