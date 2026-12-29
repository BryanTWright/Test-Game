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
    const startPos = this.player.position.clone();
    console.log('Physics update: deltaTime=', deltaTime.toFixed(3), 'input=(', input.forward, ',', input.right, ',', input.sprint, ') playerPos=(', startPos.x.toFixed(2), ',', startPos.y.toFixed(2), ',', startPos.z.toFixed(2), ')');
    const speed = input.sprint ? this.sprintSpeed : this.speed;
    const moveSpeed = speed * deltaTime;
    
    // Get camera direction from player's children
    const camera = this.player.children.find(c => c.isCamera);
    if (!camera) {
      console.error('Camera not found in player children');
      return;
    }
    
    const direction = new THREE.Vector3();
    camera.getWorldDirection(direction);
    direction.y = 0;
    direction.normalize();
    
    const right = new THREE.Vector3();
    right.crossVectors(direction, new THREE.Vector3(0, 1, 0));
    
    // Calculate movement vector
    const moveVector = new THREE.Vector3();
    
    if (input.forward !== 0) {
      moveVector.add(direction.clone().multiplyScalar(input.forward * moveSpeed));
    }
    
    if (input.right !== 0) {
      moveVector.add(right.clone().multiplyScalar(input.right * moveSpeed));
    }
    
    console.log('Move vector:', moveVector.length().toFixed(3));
    
    // Apply movement with collision detection
    if (moveVector.length() > 0) {
      const nextPosition = this.player.position.clone().add(moveVector);
      console.log('Next position:', nextPosition.x.toFixed(2), nextPosition.y.toFixed(2), nextPosition.z.toFixed(2));
      
      if (!this.checkCollision(nextPosition)) {
        this.player.position.copy(nextPosition);
        console.log('Position updated to:', this.player.position.x.toFixed(2), this.player.position.y.toFixed(2), this.player.position.z.toFixed(2));
      } else {
        console.log('Collision detected, trying axis-aligned movement');
        // Try moving in just one axis at a time
        const xOffset = new THREE.Vector3(moveVector.x, 0, 0);
        const zOffset = new THREE.Vector3(0, 0, moveVector.z);
        
        if (!this.checkCollision(this.player.position.clone().add(xOffset))) {
          this.player.position.add(xOffset);
          console.log('X movement successful');
        } else if (!this.checkCollision(this.player.position.clone().add(zOffset))) {
          this.player.position.add(zOffset);
          console.log('Z movement successful');
        } else {
          console.log('Both X and Z movement blocked by collision');
        }
      }
    } else {
      console.log('No movement, player position unchanged:', this.player.position.x.toFixed(2), this.player.position.y.toFixed(2), this.player.position.z.toFixed(2));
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
        const wallPos = wall.position;
        console.log('Collision detected with wall at (x:', wallPos.x, 'y:', wallPos.y, 'z:', wallPos.z, ')');
        console.log('  wallBox min:', wallBox.min.x, wallBox.min.y, wallBox.min.z, 'max:', wallBox.max.x, wallBox.max.y, wallBox.max.z);
        console.log('  playerBox min:', playerBox.min.x, playerBox.min.y, playerBox.min.z, 'max:', playerBox.max.x, playerBox.max.y, playerBox.max.z);
        return true;
      }
    }
    
    return false;
  }
}
