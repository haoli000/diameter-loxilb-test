# Testing LoxiLB as Diameter Load Balancer

This project tests the feasibility of using [LoxiLB](https://github.com/loxilb-io/loxilb) as a load balancer for Diameter protocol traffic. While some blog posts and discussions mention LoxiLB's potential use as a Diameter load balancer, this project was created to verify this capability. Through testing, we have discovered that LoxiLB does not yet fully support Diameter protocol load balancing requirements. The setup includes multiple freeDiameter instances to simulate a Diameter network with load balancing requirements.

## Architecture Overview

The test environment consists of:
- 1 LoxiLB instance acting as a load balancer
- 2 freeDiameter instances (peer1_1, peer1_2) acting as backend servers
- 1 freeDiameter instance (peer2) acting as a client
- SCTP protocol for Diameter communications
- Full NAT mode for load balancing

## Test Setup

### Components

- **LoxiLB**: Configured to listen on port 3868 (SCTP) and distribute traffic to backend servers
- **Backend Servers**: Two freeDiameter instances (peer1_1, peer1_2) handling Diameter requests
- **Client**: One freeDiameter instance (peer2) sending test Diameter messages
- **Network**: Custom Docker network (10.10.0.0/16) for isolation and testing

### Configuration

The test uses the following configuration:

- LoxiLB is configured in full NAT mode for SCTP traffic
- Backend servers (peer1_1, peer1_2) are weighted equally for load distribution
- Client (peer2) is configured to send all traffic to LoxiLB's VIP
- All peers use SCTP transport for Diameter messaging

### Network Architecture

```mermaid
flowchart LR
    client[Client\npeer2\n10.10.2.1]
    lb[LoxiLB\n10.10.0.1\nSCTP:3868]
    be1[Backend1\npeer1_1\n10.10.1.1]
    be2[Backend2\npeer1_2\n10.10.1.2]
    
    client -->|Diameter\nSCTP| lb
    lb -->|NAT| be1
    lb -->|NAT| be2
    
    classDef client fill:#f9f,stroke:#333,stroke-width:2px;
    classDef lb fill:#9cf,stroke:#333,stroke-width:2px;
    classDef backend fill:#9f9,stroke:#333,stroke-width:2px;
    
    class client client;
    class lb lb;
    class be1,be2 backend;
```

### Current Findings

The current test reveals some limitations in using LoxiLB for Diameter load balancing:

1. **SCTP Connection Handling**: While LoxiLB supports SCTP protocol, there are challenges with maintaining persistent SCTP associations needed for Diameter.

2. **Diameter Protocol Awareness**: LoxiLB operates at transport layer (L4) and lacks Diameter protocol awareness needed for optimal load balancing.

3. **Session Persistence**: Without Diameter protocol awareness, maintaining session stickiness becomes challenging.

## Running the Test

1. **Start the Environment**:

   ```bash
   docker-compose up --build
   ```

   This will start all components: LoxiLB, two backend freeDiameter servers, and one client.

2. **Verify LoxiLB Configuration**:

   ```bash
   docker exec loxilb loxicmd get lb
   ```

   You should see the load balancer configuration with both backends listed.

3. **Monitor Backend Logs**:

   ```bash
   docker-compose logs -f freediameter1_1 freediameter1_2
   ```

## Project Structure

- `Dockerfile`: Builds freeDiameter container image
- `docker-compose.yml`: Defines the test environment
- `conf/`: Configuration files
  - `freeDiameter_peer1.conf`, `freeDiameter_peer2.conf`: Diameter peer configurations
  - `setup-loxilb.sh`: LoxiLB configuration script
  - Test application configuration files

## Debugging

### Container Logs

```bash
# View LoxiLB logs
docker logs loxilb

# View specific freeDiameter instance logs
docker-compose logs freediameter1_1
docker-compose logs freediameter1_2
docker-compose logs freediameter2
```

### Network Debugging

```bash
# Check SCTP connections
docker exec loxilb loxicmd get lb
docker exec loxilb netstat -an | grep SCTP

# Verify connectivity
docker exec freediameter2 ping -c 1 10.10.0.1
```

## Contributing

This is a test project to evaluate LoxiLB's capabilities for Diameter load balancing. Feel free to:

1. Test with different Diameter scenarios
2. Try alternative configurations
3. Report findings or issues
4. Suggest improvements

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
