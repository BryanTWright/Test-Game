import * as THREE from 'three';
import { CameraController } from './camera.js';
import { InputHandler } from './input.js';
import { Physics } from './physics.js';
import { MapManager } from './map.js';

export class Game {
  constructor() {
    try {
      this.container = document.getElementById('game-container');
      this.scene = new THREE.Scene();
      this.camera = new THREE.PerspectiveCamera(75, window.innerWidth / window.innerHeight, 0.1, 1000);
      this.renderer = new THREE.WebGLRenderer({ antialias: true });
      this.clock = new THREE.Clock();
      
      this.init();
      window.__game = this;
      console.log('Game initialized successfully');
    } catch (error) {
      console.error('Error initializing game:', error);
      throw error;
    }
  }
  
  init() {
    // Setup renderer
    this.renderer.setSize(window.innerWidth, window.innerHeight);
    this.renderer.setPixelRatio(window.devicePixelRatio);
    this.container.appendChild(this.renderer.domElement);
    
    // Setup lighting
    this.setupLighting();
    
    // Setup map
    this.mapManager = new MapManager(this.scene);
    
    // Setup player
    this.player = new THREE.Object3D();
    this.player.position.set(-5, 2, -5); // Start in room 4 (center)
    this.scene.add(this.player);
    this.player.add(this.camera);
    
    // Setup controllers
    this.input = new InputHandler();
    this.cameraController = new CameraController(this.camera, this.container);
    this.physics = new Physics(this.player, this.mapManager.getWalls());
    console.log('Input handler created:', this.input);
    console.log('Physics created:', this.physics);
    
    // Handle window resize
    window.addEventListener('resize', () => {
      this.camera.aspect = window.innerWidth / window.innerHeight;
      this.camera.updateProjectionMatrix();
      this.renderer.setSize(window.innerWidth, window.innerHeight);
    });
    
    // Start game loop
    this.animate();
  }
  
  setupLighting() {
    // Ambient light
    const ambientLight = new THREE.AmbientLight(0x404040, 0.3);
    this.scene.add(ambientLight);
    
    // Point lights for each room
    const roomPositions = [
      { x: -15, z: -15 },
      { x: -5,  z: -15 },
      { x: 5,   z: -15 },
      { x: -15, z: -5 },
      { x: -5,  z: -5 },
      { x: 5,   z: -5 }
    ];
    
    roomPositions.forEach((pos, i) => {
      const light = new THREE.PointLight(0xffaa00, 0.5, 20);
      light.position.set(pos.x, 3, pos.z);
      this.scene.add(light);
    });
  }
  
  update() {
    const deltaTime = this.clock.getDelta();
    
    // Update physics
    const input = this.input.getMovement();
    const pos = this.player.position;
    console.log('Game update: pos=(', pos.x.toFixed(2), ',', pos.y.toFixed(2), ',', pos.z.toFixed(2), ') input=(', input.forward, ',', input.right, ',', input.sprint, ') dt=', deltaTime.toFixed(3));
    this.physics.update(deltaTime, input);
    
    // Update camera
    this.cameraController.updateRotation();
  }
  
  forceUpdate(inputOverride) {
    const deltaTime = this.clock.getDelta();
    
    // Update physics
    const input = inputOverride || this.input.getMovement();
    console.log('forceUpdate called with input:', input);
    this.physics.update(deltaTime, input);
    
    // Update camera
    this.cameraController.updateRotation();
  }
  
  animate() {
    requestAnimationFrame(() => this.animate());
    this.update();
    this.renderer.render(this.scene, this.camera);
  }
  
  reset() {
    this.player.position.set(-10, 2, -10);
    this.cameraController.reset();
  }
}
