import { LightningElement, api, wire } from 'lwc';
import { graphql, gql } from 'lightning/uiGraphQLApi';
export default class GetRecordGraphQL extends LightningElement {
    @api recordId;
    Name;
    Industry;
    @wire(graphql, {
        query: gql`
            query GetRecord($recordId: ID!) {
                uiapi {
                    query {
                        Account (
                            where: {
                                Id: { eq: $recordId}
                            }
                        ) {
                            edges {
                                node {
                                    Id
                                    Name {
                                        value
                                    }
                                    Industry {
                                        value
                                    }
                                }
                            }
                        }
                    }
                }
            }
        `,
        variables: '$variables'
    })
    WireRecord({ errors, data }) {
        if (data) {
            console.log('Data:', JSON.stringify(data));
            this.Name = data?.uiapi?.query?.Account?.edges[0]?.node?.Name?.value;
            this.Industry = data?.uiapi?.query?.Account?.edges[0]?.node?.Industry?.value;
        } else if (errors) {
            console.error('Errors:', JSON.stringify(errors));
        }
    }
    get variables() {
        return {
            recordId: this.recordId
        };
    }
}