using UnityEngine;
public class WeatherPrototype:MonoBehaviour {
 public enum WeatherMode { Clear, Rain, Snow } public WeatherMode mode=WeatherMode.Clear;
 void Start(){var g=new GameObject("WeatherParticles");g.transform.SetParent(transform,false);g.transform.localPosition=new Vector3(0,8,0);var p=g.AddComponent<ParticleSystem>();var m=p.main;m.loop=true;m.startLifetime=4;m.startSpeed=mode==WeatherMode.Snow?1.5f:16;m.startSize=mode==WeatherMode.Snow?.12f:.035f;m.maxParticles=1200;var e=p.emission;e.rateOverTime=mode==WeatherMode.Clear?0:250;var s=p.shape;s.shapeType=ParticleSystemShapeType.Box;s.scale=new Vector3(35,1,35);if(mode==WeatherMode.Clear)p.Stop();else p.Play();}
}