import { Game } from './game.js';

// Initialize game
try {
  console.log('Initializing game...');
  const game = new Game();
  console.log('Game initialized:', game);
  
  // Expose game to window for testing
  window.__game = game;
  console.log('Game exposed on window.__game');
} catch (error) {
  console.error('Error initializing game:', error);
}

// Start screen logic
const startScreen = document.getElementById('start-screen');
const startBtn = document.getElementById('start-btn');

if (startBtn && startScreen) {
  startBtn.addEventListener('click', () => {
    startScreen.style.display = 'none';
    document.getElementById('game-container').requestPointerLock();
  });
  console.log('Start button listener attached');
} else {
  console.error('Start button or screen not found');
}
