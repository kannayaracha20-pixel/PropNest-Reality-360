import { LightningElement, api, wire } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { refreshApex } from '@salesforce/apex';
import getUnits from '@salesforce/apex/UnitGridController.getUnits';
import getOpenOpportunities from '@salesforce/apex/UnitGridController.getOpenOpportunities';
import holdUnitForOpportunity from '@salesforce/apex/UnitGridController.holdUnitForOpportunity';

export default class UnitAvailabilityGrid extends LightningElement {
    @api recordId;
    wiredUnitsResult;
    wiredOppsResult;
    rawTowers = [];
    openOpportunities = [];
    selectedConfiguration = 'ALL';
    selectedFacing = 'ALL';
    selectedUnit = null;
    selectedOpportunityId = '';
    isLoading = true;
    isHolding = false;
    errorMessage = '';

    @wire(getUnits, { projectId: '$recordId' })
    wiredUnits(result) {
        this.wiredUnitsResult = result;
        const { data, error } = result;
        this.isLoading = false;
        if (data) { this.rawTowers = data; this.errorMessage = ''; }
        else if (error) { this.rawTowers = []; this.errorMessage = this.extractErrorMessage(error); }
    }

    @wire(getOpenOpportunities, { projectId: '$recordId' })
    wiredOpps(result) {
        this.wiredOppsResult = result;
        const { data } = result;
        this.openOpportunities = data ? data : [];
    }

    get configurationOptions() {
        const configs = new Set();
        this.rawTowers.forEach((t) => (t.floors || []).forEach((f) => (f.units || []).forEach((u) => { if (u.configuration) configs.add(u.configuration); })));
        return [{ label: 'All Configurations', value: 'ALL' }, ...Array.from(configs).sort().map((c) => ({ label: c, value: c }))];
    }

    get facingOptions() {
        const facings = new Set();
        this.rawTowers.forEach((t) => (t.floors || []).forEach((f) => (f.units || []).forEach((u) => { if (u.facing) facings.add(u.facing); })));
        return [{ label: 'All Facings', value: 'ALL' }, ...Array.from(facings).sort().map((f) => ({ label: f, value: f }))];
    }

    get filteredTowers() {
        return this.rawTowers.map((tower) => {
            const floors = (tower.floors || []).map((floor) => {
                const units = (floor.units || [])
                    .filter((u) => (this.selectedConfiguration === 'ALL' || u.configuration === this.selectedConfiguration) && (this.selectedFacing === 'ALL' || u.facing === this.selectedFacing))
                    .map((u) => ({ ...u, cssClass: `unit-cell ${this.getStatusClass(u.status)}`, tooltip: `${u.unitCode} | ${u.configuration || ''} | ${u.facing || ''} | ${u.status}` }));
                return { ...floor, units };
            }).filter((f) => f.units.length > 0);
            return { ...tower, floors };
        }).filter((t) => t.floors.length > 0);
    }

    get hasTowers() { return !this.isLoading && !this.errorMessage && this.filteredTowers.length > 0; }
    get isEmpty() { return !this.isLoading && !this.errorMessage && this.filteredTowers.length === 0; }
    get hasOpportunities() { return this.openOpportunities && this.openOpportunities.length > 0; }
    get opportunityOptions() { return this.openOpportunities.map((o) => ({ label: `${o.Name} (${o.StageName})`, value: o.Id })); }
    get isHoldDisabled() { return this.isHolding || !this.selectedOpportunityId || !this.hasOpportunities; }

    getStatusClass(status) {
        switch ((status || '').toLowerCase()) {
            case 'available': return 'cell-available';
            case 'blocked': return 'cell-blocked';
            case 'booked': return 'cell-booked';
            case 'sold': return 'cell-sold';
            default: return 'cell-available';
        }
    }

    handleConfigurationChange(e) { this.selectedConfiguration = e.detail.value; }
    handleFacingChange(e) { this.selectedFacing = e.detail.value; }
    handleResetFilters() { this.selectedConfiguration = 'ALL'; this.selectedFacing = 'ALL'; }

    handleUnitClick(e) {
        const unitId = e.currentTarget.dataset.unitId;
        for (const t of this.rawTowers) {
            for (const f of t.floors || []) {
                const match = (f.units || []).find((u) => u.id === unitId);
                if (match) { this.selectedUnit = match; this.selectedOpportunityId = ''; return; }
            }
        }
    }

    handleCloseModal() { this.selectedUnit = null; this.selectedOpportunityId = ''; }
    handleOpportunityChange(e) { this.selectedOpportunityId = e.detail.value; }

    async handleHoldForOpportunity() {
        if (!this.selectedUnit || !this.selectedOpportunityId) return;
        this.isHolding = true;
        const code = this.selectedUnit.unitCode;
        try {
            await holdUnitForOpportunity({ unitId: this.selectedUnit.id, opportunityId: this.selectedOpportunityId });
            this.dispatchEvent(new ShowToastEvent({ title: 'Unit Held Successfully', message: `Unit ${code} has been held for the selected Opportunity.`, variant: 'success' }));
            this.handleCloseModal();
            await Promise.all([refreshApex(this.wiredUnitsResult), refreshApex(this.wiredOppsResult)]);
        } catch (error) {
            this.dispatchEvent(new ShowToastEvent({ title: 'Unable to Hold Unit', message: this.extractErrorMessage(error), variant: 'error', mode: 'sticky' }));
        } finally {
            this.isHolding = false;
        }
    }

    extractErrorMessage(error) {
        if (!error) return 'An unexpected error occurred.';
        if (Array.isArray(error.body)) return error.body.map((e) => e.message).join(', ');
        if (error.body && typeof error.body.message === 'string') return error.body.message;
        return error.message || 'An unexpected error occurred.';
    }
}