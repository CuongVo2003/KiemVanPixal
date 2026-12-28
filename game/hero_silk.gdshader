shader_type spatial;
// Keep the hero silhouette above scenery, with the original lighting and contact shadow.
render_mode depth_test_disabled,cull_disabled,depth_draw_never,ambient_light_disabled,specular_disabled;
#include "res://game/silk_common.gdshaderinc"
