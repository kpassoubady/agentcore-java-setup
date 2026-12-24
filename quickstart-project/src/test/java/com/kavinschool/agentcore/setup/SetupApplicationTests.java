package com.kavinschool.agentcore.setup;

import org.junit.jupiter.api.Test;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.ApplicationContext;
import org.springaicommunity.agentcore.memory.AgentCoreMemoryProperties;
import org.springaicommunity.agentcore.ping.AgentCoreTaskTracker;

import static org.assertj.core.api.Assertions.assertThat;

@SpringBootTest(classes = SetupApplication.class)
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
        assertThat(applicationContext.getBean(AgentCoreMemoryProperties.class)).isNotNull();
    }
}
