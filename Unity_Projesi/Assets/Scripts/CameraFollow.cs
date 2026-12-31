using UnityEngine;
public class CameraFollow : MonoBehaviour
{
    public Transform target;
    public Vector3 offset = new Vector3(0, 4.2f, -6f);
    public float smooth = 7f;
    private float yaw;
    public void AddLook(Vector2 delta) { yaw += delta.x; }
    private void LateUpdate()
    {
        if (target == null) return;
        Quaternion orbit = Quaternion.Euler(0f, yaw, 0f);
        Vector3 desired = target.position + orbit * offset;
        transform.position = Vector3.Lerp(transform.position, desired, smooth * Time.deltaTime);
        transform.LookAt(target.position + Vector3.up * 1.1f);
    }
}