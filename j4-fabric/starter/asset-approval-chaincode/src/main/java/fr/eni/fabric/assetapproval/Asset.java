package fr.eni.fabric.assetapproval;

/**
 * Actif inscrit au registre (world state).
 *
 * @param assetId        identifiant métier, utilisé comme clé du world state
 * @param description    description libre
 * @param owner          propriétaire courant (ex. "Org1MSP", "Org2MSP" ou un nom de client)
 * @param appraisedValue valeur estimée, en unités entières (pas de float dans un registre !)
 */
public record Asset(String assetId, String description, String owner, long appraisedValue) {

    public Asset withOwner(final String newOwner) {
        return new Asset(assetId, description, newOwner, appraisedValue);
    }
}
