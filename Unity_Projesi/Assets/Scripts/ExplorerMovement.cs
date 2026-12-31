using UnityEngine;
using UnityEngine.InputSystem;
[RequireComponent(typeof(CharacterController))]
public class ExplorerMovement : MonoBehaviour
{
    public float moveSpeed = 4.2f;
    public float gravity = -18f;
    private CharacterController controller;
    private float verticalSpeed;
    private Vector2 touchMove;
    public void SetExternalMove(Vector2 value) => touchMove = Vector2.ClampMagnitude(value, 1f);
    private void Awake() => controller = GetComponent<CharacterController>();
    private void Update()
    {
        Vector2 input = touchMove;
        if (Keyboard.current != null)
        {
            if (Keyboard.current.wKey.isPressed || Keyboard.current.upArrowKey.isPressed) input.y += 1;
            if (Keyboard.current.sKey.isPressed || Keyboard.current.downArrowKey.isPressed) input.y -= 1;
            if (Keyboard.current.aKey.isPressed || Keyboard.current.leftArrowKey.isPressed) input.x -= 1;
            if (Keyboard.current.dKey.isPressed || Keyboard.current.rightArrowKey.isPressed) input.x += 1;
        }
        input = Vector2.ClampMagnitude(input, 1f);
        Vector3 move = transform.forward * input.y + transform.right * input.x;
        if (controller.isGrounded && verticalSpeed < 0) verticalSpeed = -1f;
        verticalSpeed += gravity * Time.deltaTime;
        move.y = verticalSpeed;
        controller.Move(move * moveSpeed * Time.deltaTime);
        if (input.sqrMagnitude > 0.02f)
        {
            Vector3 flat = new Vector3(move.x, 0, move.z);
            if (flat.sqrMagnitude > 0.01f)
                transform.rotation = Quaternion.Slerp(transform.rotation, Quaternion.LookRotation(flat), 10f * Time.deltaTime);
        }
    }
}