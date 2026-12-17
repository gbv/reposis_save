package de.gbv.reposis.save.solr;

import java.util.ArrayList;
import java.util.Locale;
import java.util.Objects;
import java.util.function.Supplier;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import java.util.stream.Stream;

import org.apache.logging.log4j.LogManager;
import org.apache.logging.log4j.Logger;
import org.apache.solr.common.params.ModifiableSolrParams;
import org.mycore.common.MCRSessionMgr;
import org.mycore.common.MCRSessionUtils;
import org.mycore.common.config.annotation.MCRConfigurationProxy;
import org.mycore.common.config.annotation.MCRProperty;
import org.mycore.solr.proxy.MCRSolrQueryParameterFilter;

/**
 * Removes every Solr parameter that references a restricted field, if the current user is the guest user.
 * Restricted fields are all fields whose name starts with the configured prefix.
 * <p>
 * Example:
 * <pre><code>
 * [...].Class=de.gbv.reposis.save.solr.RestrictedFieldsSolrQueryParameterFilter
 * [...].FieldPrefix=save.restricted
 * </code></pre>
 */
@MCRConfigurationProxy(proxyClass = RestrictedFieldsSolrQueryParameterFilter.Factory.class)
public class RestrictedFieldsSolrQueryParameterFilter implements MCRSolrQueryParameterFilter {

    public static final String FIELD_PREFIX_KEY = "FieldPrefix";

    private static final Logger LOGGER = LogManager.getLogger();

    private static final Pattern UNICODE_ESCAPE = Pattern.compile("\\\\u([0-9a-fA-F]{4})");

    private final String fieldPrefix;

    public RestrictedFieldsSolrQueryParameterFilter(String fieldPrefix) {
        this.fieldPrefix = Objects.requireNonNull(fieldPrefix, "Field prefix must not be null")
            .toLowerCase(Locale.ROOT);
        if (this.fieldPrefix.isBlank()) {
            throw new IllegalArgumentException("Field prefix must not be blank");
        }
    }

    @Override
    public void filter(String queryHandlerPath, ModifiableSolrParams params) {
        if (!MCRSessionUtils.isGuest(MCRSessionMgr.getCurrentSession().getUserInformation())) {
            return;
        }
        for (String name : new ArrayList<>(params.getParameterNames())) {
            String[] values = params.getParams(name);
            if (isRestricted(name) || values != null && Stream.of(values).anyMatch(this::isRestricted)) {
                LOGGER.info("Removing parameter {} referencing restricted fields from query to {}", name,
                    queryHandlerPath);
                params.remove(name);
            }
        }
    }

    private boolean isRestricted(String value) {
        return value != null && normalize(value).contains(fieldPrefix);
    }

    static String normalize(String value) {
        String current = value;
        String previous;
        do {
            previous = current;
            Matcher matcher = UNICODE_ESCAPE.matcher(current);
            current = matcher.replaceAll(
                result -> Matcher.quoteReplacement(String.valueOf((char) Integer.parseInt(result.group(1), 16))));
        } while (!current.equals(previous));
        return current.replace("\\", "").toLowerCase(Locale.ROOT);
    }

    public static class Factory implements Supplier<RestrictedFieldsSolrQueryParameterFilter> {

        @MCRProperty(name = FIELD_PREFIX_KEY)
        public String fieldPrefix;

        @Override
        public RestrictedFieldsSolrQueryParameterFilter get() {
            return new RestrictedFieldsSolrQueryParameterFilter(fieldPrefix);
        }

    }

}
