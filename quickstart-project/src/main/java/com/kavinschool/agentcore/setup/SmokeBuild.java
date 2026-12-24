package com.kavinschool.agentcore.setup;

import software.amazon.awssdk.services.bedrockagentcore.BedrockAgentCoreClient;
import software.amazon.awssdk.services.bedrockagentcorecontrol.BedrockAgentCoreControlClient;

public final class SmokeBuild {
    private SmokeBuild() {
    }

    public static void main(String[] args) {
        System.out.println(BedrockAgentCoreClient.class.getName());
        System.out.println(BedrockAgentCoreControlClient.class.getName());
        System.out.println("AGENTCORE_PIN_SMOKE_BUILD_READY");
    }
}
