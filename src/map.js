import { Room } from './room.js';

export class MapManager {
  constructor(scene) {
    this.scene = scene;
    this.rooms = [];
    this.walls = [];
    this.createMap();
  }
  
  createMap() {
    // Room dimensions
    const roomWidth = 10;
    const roomDepth = 10;
    const roomHeight = 5;
    
    // Create 6 connected rooms in a grid layout
    // Room layout:
    // 0 - 1 - 2
    // |   |   |
    // 3 - 4 - 5
    
    const roomColors = [
      0x554433, // Room 0 - brownish
      0x445544, // Room 1 - greenish
      0x444455, // Room 2 - bluish
      0x553333, // Room 3 - reddish
      0x335533, // Room 4 - dark green
      0x333355  // Room 5 - dark blue
    ];
    
    // Room positions (grid layout)
    const roomPositions = [
      { x: -15, z: -15 }, // Room 0
      { x: -5,  z: -15 }, // Room 1
      { x: 5,   z: -15 }, // Room 2
      { x: -15, z: -5 },  // Room 3
      { x: -5,  z: -5 },  // Room 4
      { x: 5,   z: -5 }   // Room 5
    ];
    
    // Create all rooms
    for (let i = 0; i < 6; i++) {
      const room = new Room(
        this.scene,
        roomPositions[i].x,
        roomPositions[i].z,
        roomWidth,
        roomDepth,
        roomHeight,
        roomColors[i]
      );
      this.rooms.push(room);
      this.walls.push(...room.getWalls());
    }
    
    // Add doors between connected rooms
    // Remove walls to create doors
    this.createDoor(0, 1, -10, -15);  // Room 0 -> Room 1
    this.createDoor(1, 2, 0, -15);    // Room 1 -> Room 2
    this.createDoor(0, 3, -15, -10);  // Room 0 -> Room 3
    this.createDoor(1, 4, -5, -10);   // Room 1 -> Room 4
    this.createDoor(2, 5, 5, -10);    // Room 2 -> Room 5
    this.createDoor(3, 4, -15, 0);    // Room 3 -> Room 4
    this.createDoor(4, 5, -5, 0);     // Room 4 -> Room 5
  }
  
  createDoor(roomAIndex, roomBIndex, x, z) {
    // Remove a section of the wall between two rooms
    // This is a simplified approach - we just don't add walls at door positions
    
    // For simplicity, we'll just leave gaps in the walls
    // The rooms are already created, so we need to remove wall segments
    
    // Actually, let's just not create walls at door positions
    // This requires modifying the Room class, but for now we'll just
    // add invisible barriers to guide movement
  }
  
  getWalls() {
    return this.walls;
  }
}
