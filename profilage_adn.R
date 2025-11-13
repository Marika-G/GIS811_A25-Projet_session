library(data.table)


# Charger les données et valider le format --------------------------------

data_adn <- fread("./adn_echantillon.csv")
head(data_adn)
dim(data_adn)

# Complétude --------------------------------------------------------------
any(is.na(data_adn))  # TRUE

which(is.na(data_adn$Date)) # aucun
which(is.na(data_adn$Client)) # aucun
which(is.na(data_adn$Produit)) # aucun
which(is.na(data_adn$Quantité)) # aucun
which(is.na(data_adn$`Prix Unitaire ($)`))
which(is.na(data_adn$`Total Vente ($)`))
sum(is.na(data_adn$`Prix Unitaire ($)`)) # 24
## Il y a 24 transactions sans prix unitaires et sans prix de vente
data_adn[which(is.na(data_adn$`Total Vente ($)`)), ]


table(data_adn$Client) # Tous les clients semblent avoir un nom réel
table(data_adn$Produit) #  transactions sont associées à un produit "Produit"

# Unicité des données -----------------------------------------------------
any(duplicated(data_adn)) # FALSE
any(duplicated(data_adn[, .(Date, Client)])) # TRUE
data_adn_key <- data_adn
data_adn_key$transactID <- apply(data_adn_key, 1, function(x) {
  paste(
    x["Date"],
    paste0(strsplit(x["Client"], " ")[[1]], collapse = ""),
    sep = "_"
  )
})
data_adn_key[transactID %in% data_adn_key$transactID[duplicated(data_adn_key$transactID)], ]


# Cohérence interne -------------------------------------------------------
data_adn_key[, validation_total := round(Quantité * `Prix Unitaire ($)`, 2)]
not_consistent_prices <- data_adn_key[!(is.na(`Prix Unitaire ($)`)) & validation_total != `Total Vente ($)`,]
nrow(not_consistent_prices)
mean(abs(not_consistent_prices[, `Total Vente ($)` - validation_total]))

## Il y a 23 transactions dont le total de la vente n'est pas cohérent avec le
## total calculé.

range_prices <- sapply(unique(data_adn$Produit), function(x){
  range(data_adn[Produit == x, `Prix Unitaire ($)`], na.rm = T)
  },
  USE.NAMES = T)

## Tous les produit ont une plage trop grande pour ne correspondre qu'à une
## variation du prix dans le temps.

range_prices <- data.table(t(range_prices), keep.rownames = "Produit")

range_prices[Produit != "Prduit", mean(V2-V1)]



