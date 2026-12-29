export class InputHandler {
  constructor() {
    this.keys = {};
    this.sprint = false;
    
    window.addEventListener('keydown', (e) => this.onKey(e, true));
    window.addEventListener('keyup', (e) => this.onKey(e, false));
  }
  
  onKey(e, isDown) {
    this.keys[e.code] = isDown;
    this.sprint = isDown && e.code === 'ShiftLeft';
  }
  
  getMovement() {
    const forward = this.keys['KeyW'] ? 1 : (this.keys['KeyS'] ? -1 : 0);
    const right = this.keys['KeyD'] ? 1 : (this.keys['KeyA'] ? -1 : 0);
    
    return { forward, right, sprint: this.sprint };
  }
}
