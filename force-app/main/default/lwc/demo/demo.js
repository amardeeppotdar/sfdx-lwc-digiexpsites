import { api } from 'lwc';
import LightningModal from 'lightning/modal';

export default class ModalDemo extends LightningModal {

    // Modal Title
    @api header = '';

    // Modal Description
    @api body = '';

    // Options passed from parent component
    @api options = [];

    /*
        Handles button click
        Returns selected option id back to parent
    */
    handleOptionClick(e) {

        // Extract option id
        const { target } = e;

        // Close modal and return selected value
        this.close(parseInt(target.dataset.id, 10));
    }

    /*
        Optional:
        Change modal size to small / medium / large
    */
    // @api size = 'large';
}