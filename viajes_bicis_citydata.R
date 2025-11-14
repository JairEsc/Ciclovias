#desde citydata
files_joint=read.csv("../../../Repositorios/Cityflow_origen_destinos/Rproj/Output/union.csv")

viajes_diarios_bici=files_joint |> dplyr::filter(travel_mode=='cycling') |> 
  dplyr::mutate(origin_geoid=substr(origin_geoid,1,5)) |> 
  dplyr::filter(origin_geoid!='')|> 
  dplyr::mutate(start_timestamp=substr(start_timestamp,1,10)) |> 
  dplyr::group_by(origin_geoid,start_timestamp) |> 
  dplyr::summarise(viajes=dplyr::n()) |> 
  dplyr::ungroup() |> 
  dplyr::group_by(origin_geoid) |> 
  dplyr::summarise(promedio_viajes_diarios=mean(viajes,na.rm=T)) |> 
  dplyr::mutate(promedio_viajes_bicicleta_diarios=round(promedio_viajes_diarios,2)) |> 
  dplyr::rename(CVEGEO=origin_geoid) |> 
  merge(municipios |> dplyr::select(CVEGEO,NOM_MUN) |> sf::st_drop_geometry(),by='CVEGEO',all.y=T)

viajes_diarios_total=files_joint |> 
  dplyr::mutate(origin_geoid=substr(origin_geoid,1,5)) |> 
  dplyr::filter(origin_geoid!='')|> 
  dplyr::mutate(start_timestamp=substr(start_timestamp,1,10)) |> 
  dplyr::group_by(origin_geoid,start_timestamp) |> 
  dplyr::summarise(viajes=dplyr::n()) |> 
  dplyr::ungroup() |> 
  dplyr::group_by(origin_geoid) |> 
  dplyr::summarise(promedio_viajes_diarios_total=mean(viajes,na.rm=T)) |> 
  dplyr::mutate(promedio_viajes_diarios_total=round(promedio_viajes_diarios_total,2)) |> 
  dplyr::rename(CVEGEO=origin_geoid)

final=merge(viajes_diarios_bici,viajes_diarios_total,by='CVEGEO')

final=final |> dplyr::select(-promedio_viajes_diarios)
final=final[,c(1,3,2,4)]
final$porcentaje=round(100*final$promedio_viajes_bicicleta_diarios/final$promedio_viajes_diarios_total,2)
final |> write.csv("../../../Tareas/CEIEGH_2025/Ciclovias/viajes_promedio_vs_viajes_totales_por_municipio.csv",row.names = F)
