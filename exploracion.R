library(sf)
library(leaflet)
ciclovias=read_sf("Inputs/Padron_ciclovias_2022-2024/Shape/Padron_ciclovias.shp")
leaflet() |> 
  addTiles() |> 
  addPolylines(data=ciclovias |> st_transform(st_crs("EPSG:4326")))
