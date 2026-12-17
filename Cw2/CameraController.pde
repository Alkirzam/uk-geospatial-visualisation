class CameraController {
  float offsetX, offsetY;
  float zoomFactor;
  
  CameraController() {
    offsetX = 0;
    offsetY = 0;
    zoomFactor = 1;
  }
  
  void apply() {
    translate(width / 2, height / 2);
    scale(zoomFactor);
    translate(offsetX, offsetY);
  }
  
  void pan(float dx, float dy) {
    // Remove any constraints to allow unlimited panning
    offsetX += dx;
    offsetY += dy;
  }
  
  void zoom(float factor) {
    zoomFactor *= factor;
    // Still keep some zoom constraints to prevent extreme values
    zoomFactor = constrain(zoomFactor, 0.1, 10);
    
    // Adjust pan speed based on zoom level
    // This makes the pan speed more natural at different zoom levels
    float zoomAdjustedPanSpeed = 10 / zoomFactor;
    println("Zoom: " + zoomFactor + ", Adjusted pan speed: " + zoomAdjustedPanSpeed);
  }
  
  void reset() {
    offsetX = 0;
    offsetY = 0;
    zoomFactor = 1;
  }
  
  // Convert screen coordinates to world coordinates
  PVector screenToWorld(float screenX, float screenY) {
    // Reverse the transformations applied in the apply() method
    float worldX = (screenX - width/2) / zoomFactor - offsetX;
    float worldY = (screenY - height/2) / zoomFactor - offsetY;
    return new PVector(worldX, worldY);
  }
}
