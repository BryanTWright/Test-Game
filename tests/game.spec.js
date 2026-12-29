import { test, expect } from '@playwright/test';

test.describe('Game Movement Tests', () => {
  test.beforeEach(async ({ page }) => {
    await page.goto('http://localhost:5173');
    // Wait for game to load
    await page.waitForSelector('#game-container');
    // Click start button
    await page.click('#start-btn');
    // Wait for start screen to hide
    await page.waitForSelector('#start-screen', { state: 'hidden' });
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
    expect(position.x).toBeCloseTo(-10);
    expect(position.y).toBeCloseTo(2);
    expect(position.z).toBeCloseTo(-10);
  });
  
  test('should move forward when W is pressed', async ({ page }) => {
    const initialZ = await page.evaluate(() => {
      return window.__game.player.position.z;
    });
    
    // Press W key
    await page.keyboard.down('KeyW');
    await page.waitForTimeout(100);
    await page.keyboard.up('KeyW');
    
    // Wait for physics update
    await page.waitForTimeout(100);
    
    const finalZ = await page.evaluate(() => {
      return window.__game.player.position.z;
    });
    
    // Should have moved forward (z should decrease)
    expect(finalZ).toBeLessThan(initialZ);
  });
  
  test('should move backward when S is pressed', async ({ page }) => {
    const initialZ = await page.evaluate(() => {
      return window.__game.player.position.z;
    });
    
    // Press S key
    await page.keyboard.down('KeyS');
    await page.waitForTimeout(100);
    await page.keyboard.up('KeyS');
    
    // Wait for physics update
    await page.waitForTimeout(100);
    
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
    
    // Press A key
    await page.keyboard.down('KeyA');
    await page.waitForTimeout(100);
    await page.keyboard.up('KeyA');
    
    // Wait for physics update
    await page.waitForTimeout(100);
    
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
    
    // Press D key
    await page.keyboard.down('KeyD');
    await page.waitForTimeout(100);
    await page.keyboard.up('KeyD');
    
    // Wait for physics update
    await page.waitForTimeout(100);
    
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
    
    // Try to move further into the wall
    await page.keyboard.down('KeyA');
    await page.waitForTimeout(200);
    await page.keyboard.up('KeyA');
    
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
    
    // Press Shift for sprint
    await page.keyboard.down('ShiftLeft');
    await page.waitForTimeout(50);
    
    // Press D while sprinting
    await page.keyboard.down('KeyD');
    await page.waitForTimeout(200);
    await page.keyboard.up('KeyD');
    
    await page.keyboard.up('ShiftLeft');
    
    // Wait for physics update
    await page.waitForTimeout(100);
    
    const finalX = await page.evaluate(() => {
      return window.__game.player.position.x;
    });
    
    // Should have moved right
    expect(finalX).toBeGreaterThan(initialX);
  });
});

test.describe('Game Map Tests', () => {
  test.beforeEach(async ({ page }) => {
    await page.goto('http://localhost:5173');
    await page.click('#start-btn');
    await page.waitForSelector('#start-screen', { state: 'hidden' });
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
