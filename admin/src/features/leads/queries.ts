import { useQuery } from '@tanstack/react-query';
import { api } from '../../api/client';
import { unwrap } from '../../api/problem';

export function useLead(orgId: string, leadId: string) {
  return useQuery({
    queryKey: ['org', orgId, 'lead', leadId],
    queryFn: ({ signal }) =>
      unwrap(
        api.GET('/orgs/{org_id}/leads/{lead_id}', {
          params: { path: { org_id: orgId, lead_id: leadId } },
          signal,
        }),
      ),
  });
}
