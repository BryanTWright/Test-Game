export class CameraController {
  constructor(camera, element) {
    this.camera = camera;
    this.element = element;
    this.pitch = 0;
    this.yaw = 0;
    this.sensitivity = 0.002;
    this.isLocked = false;
    
    this.init();
  }
  
  init() {
    this.element.addEventListener('click', () => {
      this.element.requestPointerLock();
    });
    
    document.addEventListener('pointerlockchange', () => {
      this.isLocked = document.pointerLockElement === this.element;
    });
    
    document.addEventListener('mousemove', (e) => {
      if (this.isLocked) {
        this.yaw -= e.movementX * this.sensitivity;
        this.pitch -= e.movementY * this.sensitivity;
        
        // Clamp pitch to avoid flipping
        this.pitch = Math.max(-Math.PI / 2, Math.min(Math.PI / 2, this.pitch));
        
        this.updateRotation();
      }
    });
  }
  
  updateRotation() {
    this.camera.rotation.order = 'YXZ';
    this.camera.rotation.y = this.yaw;
    this.camera.rotation.x = this.pitch;
  }
  
  reset() {
    this.yaw = 0;
    this.pitch = 0;
    this.updateRotation();
  }
}
