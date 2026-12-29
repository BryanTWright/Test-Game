import * as THREE from 'three';

export class Physics {
  constructor(player, walls) {
    this.player = player;
    this.walls = walls;
    this.speed = 5;
    this.sprintSpeed = 10;
    this.playerRadius = 0.5;
  }
  
  update(deltaTime, input) {
    const speed = input.sprint ? this.sprintSpeed : this.speed;
    const moveSpeed = speed * deltaTime;
    
    // Get camera direction
    const direction = new THREE.Vector3();
    this.player.camera.getWorldDirection(direction);
    direction.y = 0;
    direction.normalize();
    
    const right = new THREE.Vector3();
    right.crossVectors(direction, new THREE.Vector3(0, 1, 0));
    
    // Calculate movement vector
    const moveVector = new THREE.Vector3();
    
    if (input.forward !== 0) {
      moveVector.add(direction.clone().multiplyScalar(-input.forward * moveSpeed));
    }
    
    if (input.right !== 0) {
      moveVector.add(right.clone().multiplyScalar(input.right * moveSpeed));
    }
    
    // Apply movement with collision detection
    if (moveVector.length() > 0) {
      const nextPosition = this.player.position.clone().add(moveVector);
      
      if (!this.checkCollision(nextPosition)) {
        this.player.position.copy(nextPosition);
      } else {
        // Try moving in just one axis at a time
        const xOffset = new THREE.Vector3(moveVector.x, 0, 0);
        const zOffset = new THREE.Vector3(0, 0, moveVector.z);
        
        if (!this.checkCollision(this.player.position.clone().add(xOffset))) {
          this.player.position.add(xOffset);
        } else if (!this.checkCollision(this.player.position.clone().add(zOffset))) {
          this.player.position.add(zOffset);
        }
      }
    }
  }
  
  checkCollision(position) {
    const playerBox = new THREE.Box3();
    const halfSize = this.playerRadius;
    
    playerBox.min.set(position.x - halfSize, 0, position.z - halfSize);
    playerBox.max.set(position.x + halfSize, 2, position.z + halfSize);
    
    for (const wall of this.walls) {
      const wallBox = new THREE.Box3().setFromObject(wall);
      if (playerBox.intersectsBox(wallBox)) {
        return true;
      }
    }
    
    return false;
  }
}
