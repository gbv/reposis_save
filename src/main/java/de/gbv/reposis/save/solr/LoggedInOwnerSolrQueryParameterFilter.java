package de.gbv.reposis.save.solr;

import org.apache.solr.common.params.ModifiableSolrParams;
import org.mycore.common.MCRSessionMgr;
import org.mycore.common.MCRSessionUtils;
import org.mycore.solr.proxy.MCRSolrQueryParameterFilter;

/**
 * Sets the Solr parameter <code>owner</code> on the server side, so that request handlers can restrict user
 * supplied Solr queries with a filter query like <code>state:published OR {!v=$owner}</code>. Any value supplied
 * by the client is replaced. It is set to
 * <ul>
 * <li><code>-*:*</code> for the guest user, who only finds published objects,
 * <li><code>*:*</code> for all logged-in users, who find all objects.
 * </ul>
 */
public class LoggedInOwnerSolrQueryParameterFilter implements MCRSolrQueryParameterFilter {

    public static final String OWNER_PARAMETER = "owner";

    private static final String ALL_OWNERS_QUERY = "*:*";

    private static final String NO_OWNER_QUERY = "-*:*";

    @Override
    public void filter(String queryHandlerPath, ModifiableSolrParams params) {
        boolean guest = MCRSessionUtils.isGuest(MCRSessionMgr.getCurrentSession().getUserInformation());
        params.set(OWNER_PARAMETER, guest ? NO_OWNER_QUERY : ALL_OWNERS_QUERY);
    }

}
