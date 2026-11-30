const gameWidth = 1600.0;
const gameHeight = 900.0;
const gridSpacing = 50.0;

const shipSize = 44.0;
const shipSpeed = 450.0;        // pixels par seconde
const shipAcceleration = 10.0;  // plus c'est grand, moins il y a d'inertie

const bulletRadius = 5.0;
const bulletSpeed = 1100.0;
const fireInterval = 0.12; // secondes entre deux tirs

const enemySize = 36.0;
const enemySpeed = 170.0;        // pixels par seconde
const enemySpinSpeed = 2.5;      // radians par seconde
const enemySpawnPeriod = 1.2;    // secondes entre deux apparitions
const maxEnemies = 25;           // limite à l'écran
const spawnSafeRadius = 300.0;   // distance minimale avec le vaisseau

const shipInvulnerableTime = 2.0; // secondes d'invincibilité après un choc

const startingLives = 3;

const enemyPoints = 100;
const killsPerMultiplier = 10; // ennemis à tuer pour gagner +1 au multiplicateur
const maxMultiplier = 10;

const waveDuration = 20.0;      // secondes par vague
const minSpawnPeriod = 0.35;    // apparition la plus rapide possible
const spawnPeriodFactor = 0.85; // -15 % de délai à chaque vague