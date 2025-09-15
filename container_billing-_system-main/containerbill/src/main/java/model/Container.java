package model;

import imp.ContainerImpl;
import java.util.List;

public class Container {
    private int containerId;
    private double length;
    private double width;
    private double height;
    private double volume;

    // Getters and Setters
    public int getContainerId() {
        return containerId;
    }

    public void setContainerId(int containerId) {
        this.containerId = containerId;
    }

    public double getLength() {
        return length;
    }

    public void setLength(double length) {
        this.length = length;
    }

    public double getWidth() {
        return width;
    }

    public void setWidth(double width) {
        this.width = width;
    }

    public double getHeight() {
        return height;
    }

    public void setHeight(double height) {
        this.height = height;
    }

    public double getVolume() {
        return volume;
    }

    public void setVolume(double volume) {
        this.volume = volume;
    }

    // === Business Logic Methods (Call Impl) ===

    public boolean insert(int sellerId) {
        return new ContainerImpl().insertContainer(sellerId, length, width, height);
    }

    public boolean updateAllDimensions() {
        return new ContainerImpl().updateContainerLength(containerId, length) &&
               new ContainerImpl().updateContainerWidth(containerId, width) &&
               new ContainerImpl().updateContainerHeight(containerId, height);
    }

    public boolean delete() {
        return new ContainerImpl().deleteContainer(containerId);
    }

    public List<Container> getContainersBySeller(int sellerId) {
        return new ContainerImpl().getContainersBySeller(sellerId);
    }

    public double getLatestVolume(int sellerId) {
        return new ContainerImpl().getLatestContainerVolume(sellerId);
    }
}
