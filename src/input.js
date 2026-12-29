export class InputHandler {
  constructor() {
    this.keys = {};
    this.sprint = false;
    
    window.addEventListener('keydown', (e) => {
      console.log('Keydown:', e.code);
      this.onKey(e, true);
    });
    window.addEventListener('keyup', (e) => {
      console.log('Keyup:', e.code);
      this.onKey(e, false);
    });
  }
  
  onKey(e, isDown) {
    this.keys[e.code] = isDown;
    this.sprint = isDown && e.code === 'ShiftLeft';
    console.log('Input updated:', this.keys);
  }
  
  getMovement() {
    const forward = this.keys['KeyW'] ? 1 : (this.keys['KeyS'] ? -1 : 0);
    const right = this.keys['KeyD'] ? 1 : (this.keys['KeyA'] ? -1 : 0);
    
    const result = { forward, right, sprint: this.sprint };
    console.log('getMovement:', result, 'keys:', this.keys);
    return result;
  }
}
