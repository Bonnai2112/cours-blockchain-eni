/*
 * J4 – Le chaincode asset-approval en TypeScript (exemple de lecture, pas de TP).
 * Même logique que la version Java du TP13 : un transfert d'actif n'est exécuté
 * qu'après l'approbation de Org1MSP ET de Org2MSP.
 *
 * Point clé du jour : le DÉTERMINISME. Chaque peer endosseur exécute cette fonction
 * de son côté ; si deux peers produisent des écritures différentes, la Gateway
 * refuse la transaction (« ProposalResponsePayloads do not match »).
 */
import { Context, Contract, Info, Returns, Transaction } from "fabric-contract-api";

const MEMBER_ORGS = ["Org1MSP", "Org2MSP"];
const REQUIRED_APPROVALS = ["Org1MSP", "Org2MSP"];
const TRANSFER_PREFIX = "transfer";

interface Asset {
  assetId: string;
  description: string;
  owner: string;
  appraisedValue: number;
}

interface TransferRequest {
  assetId: string;
  newOwner: string;
  proposedBy: string;
  approvals: string[];
  proposedAt: string; // horodatage de la TRANSACTION, identique sur tous les peers
  txId: string;
}

@Info({ title: "AssetApproval", description: "Transfert d'actif soumis à l'approbation de Org1 et Org2" })
export class AssetApprovalContract extends Contract {
  constructor() {
    super("asset-approval");
  }

  @Transaction()
  @Returns("string")
  public async CreateAsset(
    ctx: Context,
    assetId: string,
    description: string,
    owner: string,
    appraisedValue: number,
  ): Promise<string> {
    this.requireMemberOrg(ctx);
    if (await this.assetExists(ctx, assetId)) {
      throw new Error(`ASSET_ALREADY_EXISTS: l'actif ${assetId} existe déjà`);
    }
    // Objet construit champ par champ : l'ordre des clés, donc le JSON, est le même partout.
    const asset: Asset = { assetId, description, owner, appraisedValue: Number(appraisedValue) };
    return this.put(ctx, assetId, asset);
  }

  @Transaction()
  @Returns("string")
  public async ProposeTransfer(ctx: Context, assetId: string, newOwner: string): Promise<string> {
    const mspId = this.requireMemberOrg(ctx);
    await this.getAsset(ctx, assetId);
    const key = this.transferKey(ctx, assetId);
    if ((await ctx.stub.getState(key)).length > 0) {
      throw new Error(`TRANSFER_ALREADY_PENDING: un transfert est déjà en attente pour ${assetId}`);
    }
    const request: TransferRequest = {
      assetId,
      newOwner,
      proposedBy: mspId,
      approvals: [],
      // ✗ new Date().toISOString() : chaque peer lirait SA propre horloge → endorsements différents
      // ✓ l'horodatage choisi par le client et signé dans la proposition, le même pour tous
      proposedAt: ctx.stub.getDateTimestamp().toISOString(),
      // ✗ crypto.randomUUID() ou Math.random() : même problème ; ✓ l'identifiant de transaction
      txId: ctx.stub.getTxID(),
    };
    return this.put(ctx, key, request);
  }

  @Transaction()
  @Returns("string")
  public async ApproveTransfer(ctx: Context, assetId: string): Promise<string> {
    const mspId = this.requireMemberOrg(ctx);
    const key = this.transferKey(ctx, assetId);
    const request = await this.getTransfer(ctx, key, assetId);
    if (request.approvals.includes(mspId)) {
      throw new Error(`ALREADY_APPROVED: ${mspId} a déjà approuvé le transfert de ${assetId}`);
    }
    // Tri : l'ordre des approbations ne dépend pas de l'ordre d'arrivée des transactions.
    request.approvals = [...request.approvals, mspId].sort();
    return this.put(ctx, key, request);
  }

  @Transaction()
  @Returns("string")
  public async ExecuteTransfer(ctx: Context, assetId: string): Promise<string> {
    this.requireMemberOrg(ctx);
    const asset = await this.getAsset(ctx, assetId);
    const key = this.transferKey(ctx, assetId);
    const request = await this.getTransfer(ctx, key, assetId);
    const missing = REQUIRED_APPROVALS.filter((org) => !request.approvals.includes(org));
    if (missing.length > 0) {
      throw new Error(`NOT_ENOUGH_APPROVALS: approbations manquantes pour ${assetId} : ${missing.join(", ")}`);
    }
    const transferred: Asset = { ...asset, owner: request.newOwner };
    await ctx.stub.deleteState(key);
    ctx.stub.setEvent("TransferExecuted", Buffer.from(JSON.stringify({ assetId, to: request.newOwner })));
    return this.put(ctx, assetId, transferred);
  }

  @Transaction(false)
  @Returns("string")
  public async ReadAsset(ctx: Context, assetId: string): Promise<string> {
    return JSON.stringify(await this.getAsset(ctx, assetId));
  }

  // ------------------------------------------------------------------ utilitaires

  private requireMemberOrg(ctx: Context): string {
    const mspId = ctx.clientIdentity.getMSPID();
    if (!MEMBER_ORGS.includes(mspId)) {
      throw new Error(`ACCESS_DENIED: ${mspId} n'est pas membre du consortium`);
    }
    return mspId;
  }

  private transferKey(ctx: Context, assetId: string): string {
    return ctx.stub.createCompositeKey(TRANSFER_PREFIX, [assetId]);
  }

  private async assetExists(ctx: Context, assetId: string): Promise<boolean> {
    return (await ctx.stub.getState(assetId)).length > 0;
  }

  private async getAsset(ctx: Context, assetId: string): Promise<Asset> {
    const data = await ctx.stub.getState(assetId);
    if (data.length === 0) throw new Error(`ASSET_NOT_FOUND: l'actif ${assetId} n'existe pas`);
    return JSON.parse(data.toString()) as Asset;
  }

  private async getTransfer(ctx: Context, key: string, assetId: string): Promise<TransferRequest> {
    const data = await ctx.stub.getState(key);
    if (data.length === 0) throw new Error(`TRANSFER_NOT_FOUND: aucun transfert en attente pour ${assetId}`);
    return JSON.parse(data.toString()) as TransferRequest;
  }

  private async put(ctx: Context, key: string, value: object): Promise<string> {
    const json = JSON.stringify(value);
    await ctx.stub.putState(key, Buffer.from(json));
    return json;
  }
}
