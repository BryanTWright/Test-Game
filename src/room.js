import * as THREE from 'three';

export class Room {
  constructor(scene, x, z, width, depth, height, color) {
    this.scene = scene;
    this.x = x;
    this.z = z;
    this.width = width;
    this.depth = depth;
    this.height = height;
    this.color = color;
    
    this.walls = [];
    this.create();
  }
  
  create() {
    const wallMaterial = new THREE.MeshStandardMaterial({ 
      color: this.color,
      roughness: 0.8,
      metalness: 0.1
    });
    
    const floorMaterial = new THREE.MeshStandardMaterial({ 
      color: 0x333333,
      roughness: 0.9
    });
    
    const ceilingMaterial = new THREE.MeshStandardMaterial({ 
      color: 0x444444,
      roughness: 0.9
    });
    
    // Floor
    const floor = new THREE.Mesh(
      new THREE.PlaneGeometry(this.width, this.depth),
      floorMaterial
    );
    floor.rotation.x = -Math.PI / 2;
    floor.position.set(this.x, 0, this.z);
    this.scene.add(floor);
    
    // Ceiling
    const ceiling = new THREE.Mesh(
      new THREE.PlaneGeometry(this.width, this.depth),
      ceilingMaterial
    );
    ceiling.rotation.x = Math.PI / 2;
    ceiling.position.set(this.x, this.height, this.z);
    this.scene.add(ceiling);
    
    // Walls
    const wallThickness = 1;
    
    // Front wall
    const frontWall = new THREE.Mesh(
      new THREE.BoxGeometry(this.width, this.height, wallThickness),
      wallMaterial
    );
    frontWall.position.set(this.x, this.height / 2, this.z + this.depth / 2);
    this.scene.add(frontWall);
    this.walls.push(frontWall);
    
    // Back wall
    const backWall = new THREE.Mesh(
      new THREE.BoxGeometry(this.width, this.height, wallThickness),
      wallMaterial
    );
    backWall.position.set(this.x, this.height / 2, this.z - this.depth / 2);
    this.scene.add(backWall);
    this.walls.push(backWall);
    
    // Left wall
    const leftWall = new THREE.Mesh(
      new THREE.BoxGeometry(wallThickness, this.height, this.depth),
      wallMaterial
    );
    leftWall.position.set(this.x - this.width / 2, this.height / 2, this.z);
    this.scene.add(leftWall);
    this.walls.push(leftWall);
    
    // Right wall
    const rightWall = new THREE.Mesh(
      new THREE.BoxGeometry(wallThickness, this.height, this.depth),
      wallMaterial
    );
    rightWall.position.set(this.x + this.width / 2, this.height / 2, this.z);
    this.scene.add(rightWall);
    this.walls.push(rightWall);
  }
  
  getWalls() {
    return this.walls;
  }
}
