"""Exportación del paquete sin recalcular sus apoyos ni gastar créditos."""
import bpy,pathlib,shutil

def exportar(trabajo,salida,ajustes):
    rig=next(o for o in bpy.data.objects if o.type=='ARMATURE')
    malla=next(o for o in bpy.data.objects if o.type=='MESH')
    salidas=list(bpy.data.actions)
    def curvas(a):return [f for l in a.layers for s in l.strips for c in s.channelbags for f in c.fcurves]
    for imagen in bpy.data.images:
        base = next((trabajo/'original').rglob('*All_animation.png'))
        sufijo = '_normal' if imagen.name=='normal' else '_metallic' if 'metallic' in imagen.name else '_roughness' if 'roughness' in imagen.name else ''
        ruta = base.with_name(base.stem+sufijo+'.png')
        if ruta.exists():
            destino_textura = salida/'Texturas'/ruta.name
            destino_textura.parent.mkdir(parents=True,exist_ok=True)
            if not destino_textura.exists():shutil.copy2(ruta,destino_textura)
            if imagen.packed_file is not None:imagen.unpack(method='REMOVE')
            imagen.filepath = str(destino_textura)
            imagen.reload()
            imagen.pack()
    for objeto in bpy.context.selected_objects:objeto.select_set(False)
    rig.select_set(True);malla.select_set(True)
    bpy.context.view_layer.objects.active = rig
    rig.animation_data.action = next(a for a in salidas if a.name==ajustes['clip_referencia_sin_modificar'])
    rig.animation_data.action_slot = rig.animation_data.action.slots[0]
    bpy.context.scene.frame_set(1)
    for modificador in malla.modifiers:modificador.show_viewport = True
    bpy.ops.wm.save_as_mainfile(filepath=str(salida/'Whiskerwolf_corregido.blend'))
    bpy.ops.export_scene.fbx(filepath=str(salida/'Whiskerwolf_corregido.fbx'),use_selection=True,
        add_leaf_bones=False,bake_anim=True,bake_anim_use_all_actions=True,bake_anim_use_nla_strips=False,
        bake_anim_simplify_factor=0,bake_anim_step=1.0/ajustes['submuestras_exportacion'],path_mode='COPY',embed_textures=True)
    # glTF muestrea fotogramas enteros: escala sólo su reloj de exportación y conserva duraciones.
    factor=ajustes['submuestras_exportacion']
    bpy.context.scene.render.fps *= factor
    for accion in salidas:
        for curva in curvas(accion):
            for llave in curva.keyframe_points:
                llave.co.x=(llave.co.x-1)*factor+1
                llave.handle_left.x=(llave.handle_left.x-1)*factor+1
                llave.handle_right.x=(llave.handle_right.x-1)*factor+1
            curva.update()
    bpy.ops.export_scene.gltf(filepath=str(salida/'Whiskerwolf_corregido.glb'),export_format='GLB',use_selection=True,
        export_animations=True,export_animation_mode='ACTIONS',export_frame_range=False,export_force_sampling=True,
        export_skins=True,export_all_influences=True,export_cameras=False,export_lights=False)
