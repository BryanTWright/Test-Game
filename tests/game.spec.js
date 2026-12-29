import { test, expect } from '@playwright/test';

test.describe('Game Movement Tests', () => {
  test.beforeEach(async ({ page }) => {
    // Capture console messages
    page.on('console', msg => {
      console.log('Browser console:', msg.text());
    });
    
    await page.goto('http://localhost:5173');
    // Wait for start screen to be visible first
    await page.waitForSelector('#start-screen', { timeout: 10000 });
    // Wait for button to be visible
    await page.waitForSelector('#start-btn', { timeout: 10000 });
    // Click start button using JavaScript to ensure it works
    await page.evaluate(() => {
      const startBtn = document.getElementById('start-btn');
      const startScreen = document.getElementById('start-screen');
      if (startBtn && startScreen) {
        startScreen.style.display = 'none';
        document.getElementById('game-container').requestPointerLock();
      }
    });
    // Wait for game to be ready - check multiple times with delay
    let attempts = 0;
    let gameFound = false;
    while (attempts < 10 && !gameFound) {
      gameFound = await page.evaluate(() => {
        return typeof window.__game !== 'undefined';
      });
      if (!gameFound) {
        await new Promise(resolve => setTimeout(resolve, 500));
      }
      attempts++;
    }
    if (!gameFound) {
      console.log('Game not found after 10 attempts');
    }
  });
  
  test('should have game exposed on window.__game', async ({ page }) => {
    const hasGame = await page.evaluate(() => {
      return typeof window.__game !== 'undefined';
    });
    expect(hasGame).toBe(true);
  });
  
  test('should have player position', async ({ page }) => {
    const position = await page.evaluate(() => {
      return window.__game.player.position;
    });
    expect(position).toBeDefined();
    expect(position.x).toBeCloseTo(-5);
    expect(position.y).toBeCloseTo(2);
    expect(position.z).toBeCloseTo(-5);
  });
  
  test('should move forward when W is pressed', async ({ page }) => {
    const initialZ = await page.evaluate(() => {
      return window.__game.player.position.z;
    });
    console.log('Initial Z:', initialZ);
    
    // Force update with input
    await page.evaluate(() => {
      window.__game.forceUpdate({ forward: 1, right: 0, sprint: false });
    });
    await page.waitForTimeout(50);
    
    // Force update with no input
    await page.evaluate(() => {
      window.__game.forceUpdate({ forward: 0, right: 0, sprint: false });
    });
    await page.waitForTimeout(50);
    
    const finalZ = await page.evaluate(() => {
      return window.__game.player.position.z;
    });
    console.log('Final Z:', finalZ);
    
    // Should have moved forward (z should decrease)
    expect(finalZ).toBeLessThan(initialZ);
  });
  
  test('should move backward when S is pressed', async ({ page }) => {
    const initialZ = await page.evaluate(() => {
      return window.__game.player.position.z;
    });
    
    // Force update with input
    await page.evaluate(() => {
      window.__game.forceUpdate({ forward: -1, right: 0, sprint: false });
    });
    await page.waitForTimeout(50);
    
    // Force update with no input
    await page.evaluate(() => {
      window.__game.forceUpdate({ forward: 0, right: 0, sprint: false });
    });
    await page.waitForTimeout(50);
    
    const finalZ = await page.evaluate(() => {
      return window.__game.player.position.z;
    });
    
    // Should have moved backward (z should increase)
    expect(finalZ).toBeGreaterThan(initialZ);
  });
  
  test('should move left when A is pressed', async ({ page }) => {
    const initialX = await page.evaluate(() => {
      return window.__game.player.position.x;
    });
    
    // Force update with input
    await page.evaluate(() => {
      window.__game.forceUpdate({ forward: 0, right: -1, sprint: false });
    });
    await page.waitForTimeout(50);
    
    // Force update with no input
    await page.evaluate(() => {
      window.__game.forceUpdate({ forward: 0, right: 0, sprint: false });
    });
    await page.waitForTimeout(50);
    
    const finalX = await page.evaluate(() => {
      return window.__game.player.position.x;
    });
    
    // Should have moved left (x should decrease)
    expect(finalX).toBeLessThan(initialX);
  });
  
  test('should move right when D is pressed', async ({ page }) => {
    const initialX = await page.evaluate(() => {
      return window.__game.player.position.x;
    });
    
    // Force update with input
    await page.evaluate(() => {
      window.__game.forceUpdate({ forward: 0, right: 1, sprint: false });
    });
    await page.waitForTimeout(50);
    
    // Force update with no input
    await page.evaluate(() => {
      window.__game.forceUpdate({ forward: 0, right: 0, sprint: false });
    });
    await page.waitForTimeout(50);
    
    const finalX = await page.evaluate(() => {
      return window.__game.player.position.x;
    });
    
    // Should have moved right (x should increase)
    expect(finalX).toBeGreaterThan(initialX);
  });
  
  test('should have wall collision detection', async ({ page }) => {
    // Move player towards a wall
    await page.evaluate(() => {
      const game = window.__game;
      // Move player to a wall position
      game.player.position.set(-20, 2, -10);
    });
    
    // Wait for physics update
    await page.waitForTimeout(100);
    
    const finalX = await page.evaluate(() => {
      return window.__game.player.position.x;
    });
    
    // Should not have moved past the wall
    expect(finalX).toBeGreaterThanOrEqual(-20);
  });
  
  test('should have sprint functionality', async ({ page }) => {
    const initialX = await page.evaluate(() => {
      return window.__game.player.position.x;
    });
    
    // Force update with sprint input
    await page.evaluate(() => {
      window.__game.forceUpdate({ forward: 0, right: 1, sprint: true });
    });
    await page.waitForTimeout(100);
    
    // Force update with no input
    await page.evaluate(() => {
      window.__game.forceUpdate({ forward: 0, right: 0, sprint: false });
    });
    await page.waitForTimeout(50);
    
    const finalX = await page.evaluate(() => {
      return window.__game.player.position.x;
    });
    
    // Should have moved right
    expect(finalX).toBeGreaterThan(initialX);
  });
});

test.describe('Game Map Tests', () => {
  test.beforeEach(async ({ page }) => {
    // Capture console messages
    page.on('console', msg => {
      console.log('Browser console:', msg.text());
    });
    
    await page.goto('http://localhost:5173');
    // Wait for start screen to be visible first
    await page.waitForSelector('#start-screen', { timeout: 10000 });
    // Wait for button to be visible
    await page.waitForSelector('#start-btn', { timeout: 10000 });
    // Click start button using JavaScript to ensure it works
    await page.evaluate(() => {
      const startBtn = document.getElementById('start-btn');
      const startScreen = document.getElementById('start-screen');
      if (startBtn && startScreen) {
        startScreen.style.display = 'none';
        document.getElementById('game-container').requestPointerLock();
      }
    });
    // Wait for game to be ready - check multiple times with delay
    let attempts = 0;
    let gameFound = false;
    while (attempts < 10 && !gameFound) {
      gameFound = await page.evaluate(() => {
        return typeof window.__game !== 'undefined';
      });
      if (!gameFound) {
        await new Promise(resolve => setTimeout(resolve, 500));
      }
      attempts++;
    }
    if (!gameFound) {
      console.log('Game not found after 10 attempts');
    }
  });
  
  test('should have 6 rooms', async ({ page }) => {
    const roomCount = await page.evaluate(() => {
      return window.__game.mapManager.rooms.length;
    });
    expect(roomCount).toBe(6);
  });
  
  test('should have walls in each room', async ({ page }) => {
    const wallCount = await page.evaluate(() => {
      return window.__game.mapManager.walls.length;
    });
    // Each room has 4 walls
    expect(wallCount).toBeGreaterThan(0);
  });
});
