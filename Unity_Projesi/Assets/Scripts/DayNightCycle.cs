using UnityEngine;
public class DayNightCycle : MonoBehaviour
{
    [Range(0, 1)] public float timeOfDay = 0.32f;
    public float fullDaySeconds = 300f;
    private void Update()
    {
        timeOfDay = (timeOfDay + Time.deltaTime / Mathf.Max(30f, fullDaySeconds)) % 1f;
        float angle = timeOfDay * 360f - 90f;
        transform.rotation = Quaternion.Euler(angle, 25f, 0f);
        float daylight = Mathf.Clamp01(Mathf.Sin(timeOfDay * Mathf.PI));
        Light sun = GetComponent<Light>();
        if (sun != null) sun.intensity = Mathf.Lerp(0.08f, 1.15f, daylight);
        RenderSettings.ambientLight = Color.Lerp(new Color(0.08f, 0.10f, 0.18f), new Color(0.62f, 0.68f, 0.76f), daylight);
    }
}