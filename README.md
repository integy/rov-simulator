# ROV Simulator 🤖🌊

Underwater ROV (Remotely Operated Vehicle) Simulator built with Godot 4.4

## Features

- 🎮 **Realistic Underwater Physics**
  - Buoyancy simulation
  - Water drag/resistance
  - 6-DOF movement
  
- 🌊 **Underwater Environment**
  - Dynamic water fog
  - Caustic lighting effects
  - Rising bubble particles
  
- 📡 **Telemetry UI**
  - Depth display
  - Pressure calculation
  - Velocity/heading
  
- 🔦 **Lighting**
  - ROV headlight
  - Toggle with F key

## Controls

| Key | Action |
|-----|--------|
| W/S | Forward/Backward |
| A/D | Strafe Left/Right |
| Space | Ascend |
| Shift | Descend |
| F | Toggle Headlight |
| C | Switch Camera |

## How to Run

1. **Install Godot 4.4+**
   - Download from https://godotengine.org
   
2. **Open Project**
   - Launch Godot
   - Click "Import"
   - Select this folder
   
3. **Run**
   - Press F5 or click ▶️

## Project Structure

```
rov-simulator/
├── project.godot          # Project configuration
├── main.tscn             # Main scene
├── icon.svg              # Project icon
├── scripts/
│   ├── rov_controller.gd         # ROV movement/physics
│   ├── telemetry_ui.gd          # HUD display
│   ├── underwater_environment.gd # Water effects
│   └── bubble_particles.gd     # Bubble system
└── README.md
```

## Physics Parameters

You can tweak these in the Inspector after selecting the ROV:

- **Forward Thrust**: 15.0 N
- **Vertical Thrust**: 12.0 N
- **Buoyancy**: 9.8 (counteracts gravity)
- **Water Density**: 1025 kg/m³ (seawater)
- **Drag Coefficient**: 0.5

## Future Enhancements

- [ ] Robotic arm control
- [ ] Object manipulation
- [ ] Sonar visualization
- [ ] Multiplayer (TCP/UDP)
- [ ] Recording/playback
- [ ] Obstacle avoidance AI

## License

MIT
