import { LightningElement } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import importLeads from '@salesforce/apex/DataImportWizardController.importLeads';

export default class DataImportWizard extends LightningElement {

    acceptedFormats = ['.csv'];

    handleUploadFinished(event) {

        const uploadedFiles = event.detail.files;

        if (!uploadedFiles || uploadedFiles.length === 0) {

            this.showToast(
                'Error',
                'Please select a CSV file.',
                'error'
            );

            return;
        }

        const contentDocumentId = uploadedFiles[0].documentId;

        importLeads({
            contentDocumentId: contentDocumentId
        })
        .then(result => {

            this.showToast(
                'Success',
                result.length + ' Lead records imported successfully.',
                'success'
            );

        })
        .catch(error => {

            console.error('Import failed:', error);

            let message = 'Something went wrong while importing the records.';

            if (error?.body?.message) {
                message = error.body.message;
            }

            this.showToast(
                'Import Failed',
                message,
                'error'
            );
        });
    }

    showToast(title, message, variant) {

        const event = new ShowToastEvent({
            title: title,
            message: message,
            variant: variant
        });

        this.dispatchEvent(event);
    }
}