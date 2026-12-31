using UnityEngine;
using UnityEngine.InputSystem;
public class MobileControls : MonoBehaviour
{
    public ExplorerMovement explorer;
    public CameraFollow cameraFollow;
    public VehiclePrototype vehicle;
    public float lookSensitivity = 0.12f;
    private int moveFinger = -1, lookFinger = -1;
    private Vector2 moveOrigin, moveVector, lookDelta;
    private void Update()
    {
        moveVector = Vector2.zero; lookDelta = Vector2.zero;
        var screen = Touchscreen.current;
        if (screen == null) { if (explorer != null) explorer.SetExternalMove(Vector2.zero); return; }
        foreach (var touch in screen.touches)
        {
            int id = touch.touchId.ReadValue();
            var phase = touch.phase.ReadValue();
            var pos = touch.position.ReadValue();
            if (phase == UnityEngine.InputSystem.TouchPhase.Began)
            {
                if (pos.x < Screen.width * 0.48f && pos.y < Screen.height * 0.82f && moveFinger == -1) { moveFinger = id; moveOrigin = pos; }
                else if (pos.x >= Screen.width * 0.48f && pos.y < Screen.height * 0.82f && lookFinger == -1) lookFinger = id;
            }
            if (id == moveFinger && touch.press.isPressed) moveVector = Vector2.ClampMagnitude((pos - moveOrigin) / 85f, 1f);
            if (id == lookFinger && touch.press.isPressed) lookDelta += touch.delta.ReadValue();
            if (phase == UnityEngine.InputSystem.TouchPhase.Ended || phase == UnityEngine.InputSystem.TouchPhase.Canceled)
            { if (id == moveFinger) moveFinger = -1; if (id == lookFinger) lookFinger = -1; }
        }
        if (explorer != null) explorer.SetExternalMove(moveVector);
        if (cameraFollow != null) cameraFollow.AddLook(lookDelta * lookSensitivity);
    }
    private void OnGUI()
    {
        if (!Application.isMobilePlatform) return;
        GUI.Box(new Rect(18, Screen.height - 150, 110, 110), "HAREKET");
        GUI.Box(new Rect(Screen.width - 128, Screen.height - 150, 110, 110), "KAMERA");
        if (vehicle != null && GUI.Button(new Rect(Screen.width - 150, Screen.height - 220, 132, 54), "ARACA BIN / IN"))
            vehicle.ToggleDriving();
    }
}