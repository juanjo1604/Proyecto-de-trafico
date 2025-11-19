library(httr)
library(jsonlite)

api_key <- "AIzaSyDToVtFZ_xe-ImssSzMW8Rgnr22y6apMjY"

# Coordenadas exactas de los puntos seleccionados
rutas <- data.frame(
  ruta = c("Plaza de la Bandera -> San Vicente De Paul, Santo Domingo",
           "Av. Luperon -> Maximo Gomez, Santo Domingo",
           "Av. 27 de Febrero -> malecon, Santo Domingo",
           "Nuñez de caceres, Santo Domingo",
           "Entrada Autopista Duarte Santiago -> Monumento a los Héroes, Santiago",
           "HOMS -> Plaza Internacional, Santiago",
           "Bella Terra Mall -> Hospital Cabral y Báez, Santiago"
           
  ),
  origen = c(
    "18.453651,-69.983880",   # Plaza de la Bandera
    "18.469188,-69.959660",   # Av. Luperón
    "18.478285,-69.922537",   # Av. 27 de Febrero
    "18.435147,-69.943993",   # Nuñez de Caceres, Kartodromo
    "19.448622,-70.722990",   # Entrada |Autopista Duarte Santiago
    "19.462630,-70.691409",   # HOMS
    "19.452508,-70.703535"    # Bella Terra Mall
  ),
  destino = c(
    "18.509010,-69.857728",   # San Vicente de Paúl
    "18.486571,-69.901802",   # Máximo Gómez
    "18.466798,-69.889148",   # Malecón
    "18.479783,-69.962533",   # Nuñez de Caceres, Estacion Pedro Francisco Bono
    "19.452683,-70.687407",   # Monumento a los Héroes
    "19.450239,-70.686833",   # Plaza Internacional
    "19.451861,-70.695476"    # Hospital Cabral y Báez
  )
)

resultados <- data.frame()

for (i in 1:nrow(rutas)) {
  
  url <- paste0(
    "https://maps.googleapis.com/maps/api/distancematrix/json?origins=",
    rutas$origen[i],
    "&destinations=",
    rutas$destino[i],
    "&departure_time=now&mode=driving&key=",
    api_key
  )
  
  res <- fromJSON(content(GET(url), "text"))
  elemento <- res$rows$elements[[1]]
  
  if (elemento$status == "OK") {
    
    tiempo_libre <- elemento$duration$value
    tiempo_trafico <- elemento$duration_in_traffic$value
    indice <- tiempo_trafico / tiempo_libre
    
  } else {
    
    tiempo_libre <- NA
    tiempo_trafico <- NA
    indice <- NA
  }
  
  resultados <- rbind(resultados, data.frame(
    fecha = Sys.Date(),
    ruta = rutas$ruta[i],
    hora = format(Sys.time(), "%H:%M"),
    origen = rutas$origen[i],
    destino = rutas$destino[i],
    tiempo_libre = tiempo_libre,
    tiempo_trafico = tiempo_trafico,
    indice = indice
  ))
}

fecha_hora <- Sys.time()

nombre_archivo <- paste0("trafico_", format(fecha_hora, "%Y-%m-%d_%H-%M-%S"), ".csv")

write.csv(resultados, nombre_archivo, row.names = FALSE)

cat("Archivo generado:", nombre_archivo)