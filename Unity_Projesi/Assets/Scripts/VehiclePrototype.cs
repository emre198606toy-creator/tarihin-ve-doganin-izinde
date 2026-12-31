using UnityEngine;
using UnityEngine.InputSystem;
public class VehiclePrototype : MonoBehaviour
{
    public Transform player;
    public CameraFollow cameraFollow;
    public float driveSpeed = 9f, turnSpeed = 75f;
    private Transform vehicleBody;
    private bool driving;
    private CharacterController playerController;
    private void Start()
    {
        if (player == null) { var p = GameObject.Find("Explorer"); if (p != null) player = p.transform; }
        if (player != null) playerController = player.GetComponent<CharacterController>();
        var car = GameObject.CreatePrimitive(PrimitiveType.Cube);
        car.name = "StarterVehicle";
        car.transform.position = new Vector3(3, 0.7f, 2);
        car.transform.localScale = new Vector3(2.2f, 1.1f, 4f);
        car.GetComponent<Renderer>().material.color = new Color(0.12f, 0.32f, 0.68f);
        vehicleBody = car.transform;
    }
    public bool CanEnter => player != null && vehicleBody != null && Vector3.Distance(player.position, vehicleBody.position) < 4f;
    public void ToggleDriving()
    {
        if (player == null || vehicleBody == null) return;
        if (!driving && !CanEnter) return;
        driving = !driving;
        if (playerController != null) playerController.enabled = !driving;
        if (driving)
        {
            player.position = vehicleBody.position + vehicleBody.right * 0.7f + Vector3.up * 0.8f;
            if (cameraFollow != null) cameraFollow.target = vehicleBody;
        }
        else
        {
            player.position = vehicleBody.position + vehicleBody.right * 2.5f + Vector3.up * 0.2f;
            if (cameraFollow != null) cameraFollow.target = player;
        }
    }
    private void Update()
    {
        if (Keyboard.current != null && Keyboard.current.eKey.wasPressedThisFrame) ToggleDriving();
        if (!driving || vehicleBody == null) return;
        float forward = 0f, turn = 0f;
        if (Keyboard.current != null)
        {
            if (Keyboard.current.wKey.isPressed || Keyboard.current.upArrowKey.isPressed) forward += 1;
            if (Keyboard.current.sKey.isPressed || Keyboard.current.downArrowKey.isPressed) forward -= 1;
            if (Keyboard.current.aKey.isPressed || Keyboard.current.leftArrowKey.isPressed) turn -= 1;
            if (Keyboard.current.dKey.isPressed || Keyboard.current.rightArrowKey.isPressed) turn += 1;
        }
        vehicleBody.Rotate(Vector3.up, turn * turnSpeed * Time.deltaTime);
        vehicleBody.position += vehicleBody.forward * forward * driveSpeed * Time.deltaTime;
        if (player != null) player.position = vehicleBody.position + Vector3.up * 0.8f;
    }
}