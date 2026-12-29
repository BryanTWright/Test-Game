import { Game } from './game.js';

// Initialize game
const game = new Game();

// Start screen logic
const startScreen = document.getElementById('start-screen');
const startBtn = document.getElementById('start-btn');

startBtn.addEventListener('click', () => {
  startScreen.style.display = 'none';
  document.getElementById('game-container').requestPointerLock();
});
