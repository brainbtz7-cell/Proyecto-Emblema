shader_type spatial;
render_mode blend_mix,depth_prepass_alpha;
uniform sampler2D textura:source_color,filter_linear_mipmap,repeat_enable;
varying vec3 local;
void vertex(){local=VERTEX;}
void fragment(){
 vec3 detalle=texture(textura,local.xz*.24).rgb;
 vec3 arena=vec3(.32,.29,.19)*(0.90+detalle.r*.28);
 vec3 tierra=vec3(.23,.25,.12)*(0.90+detalle.r*.28);
 ALBEDO=mix(arena,tierra,smoothstep(-8.0,22.0,-local.z));
 ALPHA=(1.0-smoothstep(-10.0,10.0,local.z))*(1.0-smoothstep(72.0,96.0,abs(local.x)));
 ROUGHNESS=.95;
}
