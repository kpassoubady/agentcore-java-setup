package com.kavinschool.agentcore.setup;

import org.junit.jupiter.api.Test;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.ApplicationContext;
import org.springaicommunity.agentcore.memory.session.AgentCoreSessionRepository;
import org.springaicommunity.agentcore.ping.AgentCoreTaskTracker;

import static org.assertj.core.api.Assertions.assertThat;

@SpringBootTest(
    classes = SetupApplication.class,
    properties = {
        "agentcore.memory.memory-id=test-memory",
        "agentcore.memory.session.enabled=true"
    }
)
class SetupApplicationTests {

    @Autowired
    private ApplicationContext applicationContext;

    @Test
    void contextLoads() {
    }

    @Test
    void runtimeStarterBeanIsAvailable() {
        assertThat(applicationContext.getBean(AgentCoreTaskTracker.class)).isNotNull();
    }

    @Test
    void memoryBeanIsAvailable() {
        assertThat(applicationContext.getBean(AgentCoreSessionRepository.class)).isNotNull();
    }
}
