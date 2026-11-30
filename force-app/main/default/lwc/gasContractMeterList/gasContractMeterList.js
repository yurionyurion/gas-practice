import { LightningElement, api, wire } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { refreshApex } from '@salesforce/apex';
import getMeterReadings from '@salesforce/apex/GasContractLwcController.getMeterReadings';
import recalculateBilling from '@salesforce/apex/GasContractLwcController.recalculateBilling';

const COLUMNS = [
    { label: '検針番号', fieldName: 'Name', type: 'text' },
    { label: '検針日', fieldName: 'ReadingDate__c', type: 'date' },
    { label: '使用量 (m³)', fieldName: 'Usage__c', type: 'number' },
    { label: '請求金額', fieldName: 'BillingAmount__c', type: 'currency', typeAttributes: { currencyCode: 'JPY' } }
];

export default class GasContractMeterList extends LightningElement {
    @api recordId;
    columns = COLUMNS;
    readings = [];
    isLoading = false;
    wiredReadingResult;

    @wire(getMeterReadings, { contractId: '$recordId' })
    wiredReadings(result) {
        this.wiredReadingResult = result;
        if (result.data) {
            this.readings = result.data;
        } else if (result.error) {
            this.showToast('取得エラー', '検針履歴の取得に失敗しました', 'error');
        }
    }

    get hasRecords() {
        return this.readings && this.readings.length > 0;
    }

    async handleCalculateClick() {
        this.isLoading = true;
        try {
            const updatedCount = await recalculateBilling({ contractId: this.recordId });
            this.showToast('計算完了', `${updatedCount} 件の未請求履歴を計算しました。`, 'success');
            await refreshApex(this.wiredReadingResult);
        } catch (error) {
            this.showToast('エラー', '計算処理中にエラーが発生しました', 'error');
        } finally {
            this.isLoading = false;
        }
    }

    showToast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({ title, message, variant }));
    }
}