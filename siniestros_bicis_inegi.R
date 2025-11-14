siniestros_totales="../../../Repositorios/Accidentes_Mapa/Datos/" |> list.files(full.names = T,recursive = T,pattern = ".shp$") |>
  lapply(sf::read_sf) 

siniestros_totales=do.call(rbind,siniestros_totales)
siniestros_totales_hgo=siniestros_totales |> 
  dplyr::filter(EDO==13)

municipios=sf::read_sf("../../../Reutilizables/Cartografia/municipiosjair.shp")


siniestros_totales=siniestros_totales_hgo |> sf::st_drop_geometry() |> dplyr::group_by(MPIO) |> 
  dplyr::summarise(num_siniestros=dplyr::n())
siniestros_bicis=siniestros_totales_hgo |> sf::st_drop_geometry() |> 
  dplyr::filter(BICICLETA>0)|> dplyr::group_by(MPIO) |> 
  dplyr::summarise(num_siniestros_bicis=dplyr::n())
siniestros_bicis_c_heridos=siniestros_totales_hgo |> sf::st_drop_geometry() |> 
  dplyr::filter(BICICLETA>0 & CICLHERIDO>0)|> dplyr::group_by(MPIO) |> 
  dplyr::summarise(num_siniestros_bicis_c_heridos=dplyr::n())


siniestros_inegi=merge(siniestros_bicis,siniestros_totales,by ='MPIO',all.y=T )
siniestros_inegi=merge(siniestros_inegi,siniestros_bicis_c_heridos,by='MPIO',all.x=T)


siniestros_inegi_final=merge(siniestros_inegi |> 
                         dplyr::rename(CVE_MUN=MPIO) |> 
                         dplyr::mutate(CVE_MUN=sprintf("%03d",CVE_MUN)),municipios |> dplyr::select(CVE_MUN,NOM_MUN) |> sf::st_drop_geometry(),by='CVE_MUN',all.x=T
                       )
siniestros_inegi_final=siniestros_inegi_final[,c(1,5,3,2,4)]
siniestros_inegi_final$num_siniestros_bicis[is.na(siniestros_inegi_final$num_siniestros_bicis)]=0
siniestros_inegi_final$num_siniestros_bicis_c_heridos[is.na(siniestros_inegi_final$num_siniestros_bicis_c_heridos)]=0
siniestros_inegi_final$porcentaje_bicis_vs_total=round(100*siniestros_inegi_final$num_siniestros_bicis/siniestros_inegi_final$num_siniestros,2)
siniestros_inegi_final |> write.csv("../../../Tareas/CEIEGH_2025/Ciclovias/siniestros_2021_a_2023_c_heridos.csv",row.names = F)
