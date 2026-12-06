import { useQuery } from '@tanstack/react-query';
import { api, type components } from '../../api/client';
import { ApiProblem, unwrap } from '../../api/problem';

export type Quote = components['schemas']['QuotationDetail'];
export type Draft = components['schemas']['QuotationDraft'];
export type Offer = Draft['offer'];
export const quotesPath = '/orgs/{org_id}/admin/quotations';
export const quotePath = '/orgs/{org_id}/admin/quotations/{quote_id}';
export const packagesPath = '/orgs/{org_id}/admin/quotation-packages';
export const packagePath = '/orgs/{org_id}/admin/quotation-packages/{package_id}';

export function usePackages(orgId: string) {
  return useQuery({
    queryKey: ['org', orgId, 'quote-packages'],
    queryFn: ({ signal }) =>
      unwrap(api.GET(packagesPath, { params: { path: { org_id: orgId } }, signal })),
  });
}

export function errorMessage(error: unknown) {
  if (error instanceof ApiProblem) return Object.values(error.fields).join(' ') || error.message;
  return error instanceof Error ? error.message : 'Please try again.';
}
